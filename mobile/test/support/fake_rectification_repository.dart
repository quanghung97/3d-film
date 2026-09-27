import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/failures/api_exception_failure_mapping.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_confidence_tier.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';
import 'package:meta/meta.dart';

/// Deterministic, scripted stand-in for the real rectification backend
/// (`backend/src/modules/rectification`), so the UI/bloc can be built against
/// the real [IRectificationRepository] contract before HTTP/SSE wiring lands
/// (see the API contract note,
/// `docs/specs/planning/rectification/rectification-2026-09-19-api-contract.md`).
///
/// Scripted sequence per session: the first turn ([startSession]) returns one
/// opening assistant question; each of the next three [sendAnswer] calls
/// returns one more scripted follow-up question; the fourth call returns the
/// terminal [RectificationProposedTimesTurnEvent] with the three Figma
/// candidates (`14:23` 90%, `15:07` 65%, `13:45` 42%) and moves the session to
/// [RectificationStatus.proposed]. Further calls past the terminal turn are
/// only reachable while exercising the [RectificationConstants.maxQuestions]
/// cap and return a generic acknowledgement.
///
/// Test-only support double (`test/support/`), not part of the app's DI
/// graph: [RectificationRepositoryImpl] is the sole production binding for
/// [IRectificationRepository].
class FakeRectificationRepository implements IRectificationRepository {
  FakeRectificationRepository();

  /// Overridable in tests so elapsed time (turn timestamps, `firstAppliedAt`,
  /// the free-swap window boundary) is controllable without a real timer.
  /// A mutable field, not a constructor parameter: injectable's generator
  /// cannot resolve a bare function-typed constructor dependency, and this
  /// class is only ever constructed with zero arguments in production.
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  final Map<String, _FakeSession> _sessions = {};
  String? _mostRecentSessionId;
  int _sessionSequence = 0;

  static const _scriptedFollowUps = [
    'Bạn có nhớ mình sinh vào mùa nào trong năm không?',
    'Lúc bạn chào đời, trời còn sáng hay đã tối?',
    'Gia đình có kể lại việc gì đặc biệt xảy ra ngay trước hoặc sau khi bạn sinh không?',
  ];

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) async* {
    final timeRangeLimit = knownTime != null
        ? _padKnownTime(knownTime)
        : estimatedWindow ??
              (throw _apiError(
                code: AppErrorCodeConstants.validationFailed,
                message: 'Either knownTime or estimatedWindow is required',
              ));

    final sessionId = 'rect-session-${_sessionSequence++}';
    final now = clock();
    final opening = _assistantMessage(
      'opening-$sessionId',
      'Chào bạn, tôi là The Priest. Chúng ta sẽ cùng xác định giờ sinh chính xác của bạn qua vài câu hỏi.',
      now,
    );

    final session = _FakeSession(
      id: sessionId,
      isFirst: _sessions.isEmpty,
      timeRangeLimit: timeRangeLimit,
      messages: [opening],
    );
    _sessions[sessionId] = session;
    _mostRecentSessionId = sessionId;

    yield RectificationSessionStartedTurnEvent(sessionId);
    yield RectificationMessageTurnEvent(opening);
  }

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) async* {
    final session = _sessions[sessionId];
    if (session == null) {
      throw _apiError(
        code: AppErrorCodeConstants.invalidResourceState,
        message: 'Unknown rectification session: $sessionId',
      );
    }
    if (session.questionCount >= RectificationConstants.maxQuestions) {
      throw _apiError(
        code: AppErrorCodeConstants.validationFailed,
        message:
            'Question-count bound exceeded '
            '(${RectificationConstants.maxQuestions})',
      );
    }

    final now = clock();
    session.messages.add(
      RectificationMessage(
        id: 'user-$sessionId-${session.questionCount}',
        content: message,
        author: RectificationMessageAuthor.user,
        createdAt: now,
      ),
    );
    session.questionCount += 1;

    if (session.questionCount <= _scriptedFollowUps.length) {
      final reply = _assistantMessage(
        'reply-$sessionId-${session.questionCount}',
        _scriptedFollowUps[session.questionCount - 1],
        now,
      );
      session.messages.add(reply);
      yield RectificationMessageTurnEvent(reply);
      return;
    }

    if (session.questionCount == _scriptedFollowUps.length + 1 &&
        session.proposedTimes.isEmpty) {
      final proposedTimes = _scriptedProposedTimes();
      session.proposedTimes.addAll(proposedTimes);
      session.status = RectificationStatus.proposed;
      yield RectificationProposedTimesTurnEvent(proposedTimes);
      return;
    }

    final reply = _assistantMessage(
      'reply-$sessionId-${session.questionCount}',
      'Cảm ơn bạn, tôi đã ghi nhận câu trả lời.',
      now,
    );
    session.messages.add(reply);
    yield RectificationMessageTurnEvent(reply);
  }

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    final session = _requireSession(sessionId);
    if (session.status != RectificationStatus.proposed) {
      throw _stateConflict(
        'Session $sessionId is not Proposed (status: ${session.status.wireValue})',
      );
    }

    final now = clock();
    session.selectedTimeId = proposedTimeId;
    session.status = RectificationStatus.applied;
    session.firstAppliedAt = now;
    session.freeSwapUntil = _endOfDayPlusFreeSwapWindow(now);

    return session.toEntity();
  }

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    final session = _requireSession(sessionId);
    if (session.status != RectificationStatus.applied) {
      throw _stateConflict(
        'Session $sessionId is not Applied (status: ${session.status.wireValue})',
      );
    }

    final now = clock();
    final freeSwapUntil = session.freeSwapUntil;
    if (freeSwapUntil == null || now.isAfter(freeSwapUntil)) {
      throw _apiError(
        code: AppErrorCodeConstants.quotaExceeded,
        message: 'Outside the free-swap window',
      );
    }

    session.selectedTimeId = proposedTimeId;
    return session.toEntity();
  }

  @override
  Future<RectificationSession?> loadCurrentSession() async {
    final id = _mostRecentSessionId;
    if (id == null) return null;
    return _sessions[id]?.toEntity();
  }

  /// The caller's plan, as the backend's entitlement reader would report it.
  /// Settable so a test can exercise the free-tier branches.
  @visibleForTesting
  PaymentPlan plan = PaymentPlan.pro;

  /// Monthly re-rectification slots left. Settable so a test can exercise
  /// the exhausted-allowance branches.
  @visibleForTesting
  int quotaRemaining = 1;

  /// Drives a whole session to `applied` — start, answer through the
  /// scripted follow-ups to a terminal result, apply the first proposal —
  /// and returns its id.
  ///
  /// Shortcut for the several tests that only need the *state after* a
  /// rectification (an applied session inside its free-swap window), not the
  /// Q&A that produced it.
  @visibleForTesting
  Future<String> applyFirstProposal() async {
    String? sessionId;
    await for (final event in startSession(knownTime: '14:00')) {
      if (event is RectificationSessionStartedTurnEvent) {
        sessionId = event.sessionId;
      }
    }
    final id = sessionId!;

    var proposals = const <ProposedTime>[];
    while (proposals.isEmpty) {
      await for (final event in sendAnswer(sessionId: id, message: 'answer')) {
        if (event is RectificationProposedTimesTurnEvent) {
          proposals = event.proposedTimes;
        }
      }
    }

    await apply(sessionId: id, proposedTimeId: proposals.first.id);
    return id;
  }

  /// How many times `loadRecommendation` has been called, so a test can
  /// assert that a cached verdict spared the round-trip.
  @visibleForTesting
  int recommendationCallCount = 0;

  @override
  Future<RectificationRecommendation> loadRecommendation() async {
    recommendationCallCount++;
    final applied = _sessions.values
        .where((session) => session.status == RectificationStatus.applied)
        .lastOrNull;
    // The same comparison the backend makes, against this fake's own clock
    // so a test can move the window without touching the system date.
    final isWithinWindow =
        applied?.freeSwapUntil != null &&
        !clock().isAfter(applied!.freeSwapUntil!);
    final limit = plan == PaymentPlan.free ? 0 : 1;

    return RectificationRecommendation(
      plan: plan,
      quotaRemaining: plan == PaymentPlan.free ? 0 : quotaRemaining,
      quotaLimit: limit,
      hasAnySession: _sessions.isNotEmpty,
      isWithinFreeSwapWindow: isWithinWindow,
      // A moment, not a midnight: the backend reports the instant the counter
      // clears, which outside production is minutes away rather than the 1st
      // of next month.
      proResetIn: limit == 0 ? null : DateTime(2026, 10, 1, 9, 30),
      appliedSessionId: applied?.id,
      freeSwapUntil: applied?.freeSwapUntil,
      proposedTimes: applied?.toEntity().proposedTimes ?? const [],
    );
  }

  _FakeSession _requireSession(String sessionId) {
    final session = _sessions[sessionId];
    if (session == null) {
      throw _apiError(
        code: AppErrorCodeConstants.invalidResourceState,
        message: 'Unknown rectification session: $sessionId',
      );
    }
    return session;
  }

  AppFailure _stateConflict(String message) => _apiError(
    code: AppErrorCodeConstants.invalidResourceState,
    message: message,
  );

  /// Builds the failure a real repository would throw for [code].
  ///
  /// Runs the envelope through the production `toAppFailure` mapper rather
  /// than naming a reason directly, so a change to the code-to-reason table
  /// shows up here instead of letting the fake drift from the real boundary.
  AppFailure _apiError({required String code, required String message}) =>
      ApiException.fromResponse(
        ApiResponse<dynamic>(
          success: false,
          message: message,
          error: ApiError(code: code),
        ),
      ).toAppFailure();

  RectificationMessage _assistantMessage(
    String id,
    String content,
    DateTime now,
  ) => RectificationMessage(
    id: id,
    content: content,
    author: RectificationMessageAuthor.assistant,
    createdAt: now,
  );

  /// Case A padding: `knownTime` ± `KNOWN_TIME_PADDING_HOURS`, mirroring the
  /// backend's `padKnownTime()`.
  TimeWindow _padKnownTime(String knownTime) {
    final parts = knownTime.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final reference = DateTime(2000, 1, 1, hour, minute);
    const padding = Duration(
      hours: RectificationConstants.knownTimePaddingHours,
    );
    final start = reference.subtract(padding);
    final end = reference.add(padding);
    return TimeWindow(start: _toHHMM(start), end: _toHHMM(end));
  }

  String _toHHMM(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  DateTime _endOfDayPlusFreeSwapWindow(DateTime now) {
    final day = DateTime(now.year, now.month, now.day);
    return DateTime(
      day.year,
      day.month,
      day.day + RectificationConstants.freeSwapWindowDays,
      23,
      59,
      59,
      999,
    );
  }

  List<ProposedTime> _scriptedProposedTimes() => const [
    ProposedTime(
      id: 'proposal-1',
      finalTime: '14:23:00',
      ascSign: 'Simha (Sư Tử)',
      confidenceTier: RectificationConfidenceTier.veryHigh,
      confidenceScore: 90,
      rationale: 'Phương án đang áp dụng',
    ),
    ProposedTime(
      id: 'proposal-2',
      finalTime: '15:07:00',
      ascSign: 'Simha (Sư Tử)',
      confidenceTier: RectificationConfidenceTier.high,
      confidenceScore: 65,
      rationale: 'Khớp hạn thiên di gia đình',
    ),
    ProposedTime(
      id: 'proposal-3',
      finalTime: '13:45:00',
      ascSign: 'Karka (Cự Giải)',
      confidenceTier: RectificationConfidenceTier.moderate,
      confidenceScore: 42,
      rationale: 'Hạn tài lộc lệch',
    ),
  ];
}

/// Mutable in-memory session state kept by [FakeRectificationRepository].
class _FakeSession {
  _FakeSession({
    required this.id,
    required this.isFirst,
    required this.timeRangeLimit,
    required this.messages,
  });

  final String id;
  final bool isFirst;
  final TimeWindow timeRangeLimit;
  final List<RectificationMessage> messages;
  final List<ProposedTime> proposedTimes = [];

  RectificationStatus status = RectificationStatus.collecting;
  int questionCount = 0;
  String? selectedTimeId;
  DateTime? firstAppliedAt;
  DateTime? freeSwapUntil;

  RectificationSession toEntity() => RectificationSession(
    id: id,
    status: status,
    isFirst: isFirst,
    timeRangeLimit: timeRangeLimit,
    questionCount: questionCount,
    proposedTimes: List.unmodifiable(proposedTimes),
    messages: List.unmodifiable(messages),
    selectedTimeId: selectedTimeId,
    firstAppliedAt: firstAppliedAt,
    freeSwapUntil: freeSwapUntil,
  );
}
