import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';

import '../../../support/fake_rectification_repository.dart';

void main() {
  group('RectificationQaState derived getters', () {
    test('defaults: no result, not sending, not locked', () {
      const state = RectificationQaState(sessionId: 'session-1');
      expect(state.hasResult, isFalse);
      expect(state.isSending, isFalse);
      expect(state.isComposerLocked, isFalse);
      expect(state.topProposedTime, isNull);
    });

    test('isComposerLocked flips at RectificationConstants.maxQuestions', () {
      const locked = RectificationQaState(
        sessionId: 'session-1',
        answeredCount: RectificationConstants.maxQuestions,
      );
      expect(locked.isComposerLocked, isTrue);

      const notLocked = RectificationQaState(
        sessionId: 'session-1',
        answeredCount: RectificationConstants.maxQuestions - 1,
      );
      expect(notLocked.isComposerLocked, isFalse);
    });
  });

  group('RectificationQaBloc', () {
    late FakeRectificationRepository repository;

    setUp(() => repository = FakeRectificationRepository());

    Future<String> startFakeSession() async {
      String? sessionId;
      await for (final event in repository.startSession(
        estimatedWindow: const TimeWindow(start: '10:00', end: '14:00'),
      )) {
        if (event is RectificationSessionStartedTurnEvent) {
          sessionId = event.sessionId;
        }
      }
      return sessionId!;
    }

    test('started hydrates the opening turn from the session', () async {
      final sessionId = await startFakeSession();
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.messages, isNotEmpty);
      expect(
        bloc.state.messages.single.author,
        RectificationMessageAuthor.assistant,
      );
      expect(bloc.state.answeredCount, 0);
    });

    test('started surfaces a failure for an unknown session id', () async {
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.started('missing-session'));
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.failure);
      expect(bloc.state.error, isNotNull);
    });

    test('answerSubmitted appends the user turn then the assistant reply, '
        'incrementing answeredCount', () async {
      final sessionId = await startFakeSession();
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      bloc.add(const RectificationQaEvent.answerSubmitted('Mùa hè'));
      await pumpEventQueue();

      expect(bloc.state.answeredCount, 1);
      expect(bloc.state.messages.length, 3); // opening + user + reply
      expect(bloc.state.messages[1].author, RectificationMessageAuthor.user);
      expect(bloc.state.messages[1].content, 'Mùa hè');
      expect(
        bloc.state.messages[2].author,
        RectificationMessageAuthor.assistant,
      );
      expect(bloc.state.sendStatus, AppBlocStatus.success);
    });

    test('a blank answer is a no-op', () async {
      final sessionId = await startFakeSession();
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      bloc.add(const RectificationQaEvent.answerSubmitted('   '));
      await pumpEventQueue();

      expect(bloc.state.answeredCount, 0);
      expect(bloc.state.messages.length, 1);
    });

    test('the fourth answer surfaces the terminal proposed times and stops '
        'accepting further answers', () async {
      final sessionId = await startFakeSession();
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      for (final answer in ['Mùa hè', 'Sáng sớm', 'Không có gì đặc biệt']) {
        bloc.add(RectificationQaEvent.answerSubmitted(answer));
        await pumpEventQueue();
      }

      expect(bloc.state.hasResult, isFalse);
      expect(bloc.state.answeredCount, 3);

      bloc.add(const RectificationQaEvent.answerSubmitted('Đó là tất cả'));
      await pumpEventQueue();

      expect(bloc.state.hasResult, isTrue);
      expect(bloc.state.proposedTimes, hasLength(3));
      expect(bloc.state.topProposedTime, bloc.state.proposedTimes.first);
      expect(bloc.state.answeredCount, 4);

      // No further answers accepted once a result has arrived.
      bloc.add(const RectificationQaEvent.answerSubmitted('one more?'));
      await pumpEventQueue();
      expect(bloc.state.answeredCount, 4);
    });

    test('a second rapid answerSubmitted does not send twice while the '
        'first is still in flight', () async {
      final sessionId = await startFakeSession();
      final countingRepository = _CountingRectificationRepository(repository);
      final bloc = RectificationQaBloc(
        countingRepository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      bloc
        ..add(const RectificationQaEvent.answerSubmitted('Mùa hè'))
        ..add(const RectificationQaEvent.answerSubmitted('Mùa hè lần nữa'));
      await pumpEventQueue();

      expect(countingRepository.sendAnswerCallCount, 1);
      expect(bloc.state.answeredCount, 1);
    });

    test(
      'answerSubmitted surfaces a repository failure via sendStatus',
      () async {
        final bloc = RectificationQaBloc(
          _FailingRectificationRepository(),
          const NoopAnalyticsService(),
        );
        addTearDown(bloc.close);

        bloc.add(const RectificationQaEvent.started('session-1'));
        await pumpEventQueue();

        bloc.add(const RectificationQaEvent.answerSubmitted('Mùa hè'));
        await pumpEventQueue();

        expect(bloc.state.sendStatus, AppBlocStatus.failure);
        expect(bloc.state.error, isNotNull);
      },
    );

    test('applyRequested applies the selected proposal and sets applyStatus '
        'to success (REQ-RECT-02)', () async {
      final sessionId = await startFakeSession();
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      for (final answer in [
        'Mùa hè',
        'Sáng sớm',
        'Không có gì đặc biệt',
        'Xong',
      ]) {
        bloc.add(RectificationQaEvent.answerSubmitted(answer));
        await pumpEventQueue();
      }

      expect(bloc.state.hasResult, isTrue);
      final proposedTimeId = bloc.state.topProposedTime!.id;

      bloc.add(RectificationQaEvent.applyRequested(proposedTimeId));
      await pumpEventQueue();

      expect(bloc.state.applyStatus, AppBlocStatus.success);
    });

    test('applyRequested surfaces a repository failure via applyStatus '
        '(session not yet Proposed)', () async {
      final sessionId = await startFakeSession();
      final bloc = RectificationQaBloc(
        repository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      // The session is still Collecting (no result yet), so the fake
      // repository's Proposed-state guard rejects the apply.
      bloc.add(const RectificationQaEvent.applyRequested('proposal-1'));
      await pumpEventQueue();

      expect(bloc.state.applyStatus, AppBlocStatus.failure);
      expect(bloc.state.error, isNotNull);
    });

    test('streaming partials for the same message id upsert in place instead '
        'of stacking, so a real streaming backend only ever shows one '
        'assistant message per turn', () async {
      final streamingRepository = _StreamingRectificationRepository();
      final bloc = RectificationQaBloc(
        streamingRepository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(const RectificationQaEvent.started('session-stream'));
      await pumpEventQueue();
      final openingCount = bloc.state.messages.length;

      bloc.add(const RectificationQaEvent.answerSubmitted('Mùa hè'));
      await pumpEventQueue();

      // opening turn + user answer + exactly one assistant reply, even
      // though the repository streamed 3 partial deltas plus 1 final.
      expect(bloc.state.messages.length, openingCount + 2);
      final assistantReply = bloc.state.messages.last;
      expect(assistantReply.id, 'streaming-reply');
      expect(assistantReply.content, 'Chào bạn, tôi hiểu rồi.');
      expect(assistantReply.isStreaming, isFalse);
    });

    test('a second rapid applyRequested does not apply twice while the first '
        'is still in flight', () async {
      final sessionId = await startFakeSession();

      // The fake repository's `apply()` resolves within a single Future
      // hop, faster than the second event even reaches its handler, so a
      // natural back-to-back dispatch never actually overlaps in time.
      // Gate `apply()` open so the first call is genuinely still in
      // flight when the second `applyRequested` is dispatched — the same
      // technique `rectification_qa_screen_test.dart`'s
      // `_GatedRepository` uses for `loadCurrentSession`.
      final gate = Completer<void>();
      final gatedRepository = _GatedApplyRectificationRepository(
        repository,
        gate.future,
      );
      final bloc = RectificationQaBloc(
        gatedRepository,
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      bloc.add(RectificationQaEvent.started(sessionId));
      await pumpEventQueue();

      for (final answer in [
        'Mùa hè',
        'Sáng sớm',
        'Không có gì đặc biệt',
        'Xong',
      ]) {
        bloc.add(RectificationQaEvent.answerSubmitted(answer));
        await pumpEventQueue();
      }
      final proposedTimeId = bloc.state.topProposedTime!.id;

      bloc
        ..add(RectificationQaEvent.applyRequested(proposedTimeId))
        ..add(RectificationQaEvent.applyRequested(proposedTimeId));
      await pumpEventQueue();

      expect(
        bloc.state.applyStatus,
        AppBlocStatus.loading,
        reason: 'the first apply must still be pending behind the gate',
      );
      expect(gatedRepository.applyCallCount, 1);

      gate.complete();
      await pumpEventQueue();

      expect(bloc.state.applyStatus, AppBlocStatus.success);
      expect(gatedRepository.applyCallCount, 1);
    });
  });

  group('RectificationQaBloc sessionRequested (forward from screening)', () {
    const args = RectificationQaStartArgs(
      summary: 'Chỉ biết khoảng giờ · Buổi sáng',
      estimatedWindow: TimeWindow(start: '06:00', end: '11:00'),
    );

    test('renders the screening recap before the repository yields '
        'anything', () async {
      final gate = Completer<void>();
      final bloc = RectificationQaBloc(
        _GatedStartRectificationRepository(
          _StreamingRectificationRepository(),
          gate.future,
        ),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(args));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.messages.single.content, args.summary);
      expect(
        bloc.state.messages.single.author,
        RectificationMessageAuthor.user,
      );
      expect(
        bloc.state.sessionId,
        isEmpty,
        reason: 'the bubble must not wait on the session id',
      );

      gate.complete();
      await pumpEventQueue();
    });

    test('appends only the notes the user actually filled in', () async {
      final bloc = RectificationQaBloc(
        _StreamingRectificationRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(
        const RectificationQaEvent.sessionRequested(
          RectificationQaStartArgs(
            summary: 'Biết chính xác · 16:00',
            knownTime: '16:00',
            caseNote: '  mom said noon  ',
            periodNote: '   ',
          ),
        ),
      );
      await pumpEventQueue();

      final userMessages = bloc.state.messages
          .where((m) => m.author == RectificationMessageAuthor.user)
          .map((m) => m.content)
          .toList();
      expect(userMessages, ['Biết chính xác · 16:00', 'mom said noon']);
    });

    test('adopts the session id and folds the opening assistant turn into '
        'the same history', () async {
      final bloc = RectificationQaBloc(
        _StreamingRectificationRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(args));
      await pumpEventQueue();

      expect(bloc.state.sessionId, 'session-stream');
      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.messages.map((m) => m.content), [
        args.summary,
        'Chào bạn',
      ]);
    });

    test('does not count the screening recap as an answered question '
        '(REQ-RECT-05)', () async {
      final bloc = RectificationQaBloc(
        _StreamingRectificationRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(args));
      await pumpEventQueue();

      expect(bloc.state.answeredCount, 0);
    });

    test('surfaces a start failure as the first-load failure phase', () async {
      final bloc = RectificationQaBloc(
        _FailingRectificationRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);

      bloc.add(const RectificationQaEvent.sessionRequested(args));
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.failure);
      expect(bloc.state.error, isNotNull);
    });

    test('rapid double sessionRequested starts exactly one session', () async {
      final counting = _CountingRectificationRepository(
        _StreamingRectificationRepository(),
      );
      final bloc = RectificationQaBloc(counting, const NoopAnalyticsService());
      addTearDown(bloc.close);

      bloc
        ..add(const RectificationQaEvent.sessionRequested(args))
        ..add(const RectificationQaEvent.sessionRequested(args));
      await pumpEventQueue();

      expect(counting.startSessionCallCount, 1);
    });
  });
}

/// Delays [IRectificationRepository.startSession]'s first event until
/// [_gate] completes, so a test can observe the pre-network state.
final class _GatedStartRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _GatedStartRectificationRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) async* {
    await _gate;
    yield* _delegate.startSession(
      knownTime: knownTime,
      estimatedWindow: estimatedWindow,
    );
  }

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}

/// Simulates a real streaming backend that yields several partial deltas
/// then one final message sharing the same id, unlike the fake's
/// one-event-per-turn script.
final class _StreamingRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      throw UnimplementedError();

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) async* {
    yield const RectificationSessionStartedTurnEvent('session-stream');
    yield RectificationMessageTurnEvent(
      RectificationMessage(
        id: 'opening',
        content: 'Chào bạn',
        author: RectificationMessageAuthor.assistant,
        createdAt: DateTime(2026),
      ),
    );
  }

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession?> loadCurrentSession() async =>
      RectificationSession(
        id: 'session-stream',
        status: RectificationStatus.collecting,
        isFirst: true,
        timeRangeLimit: const TimeWindow(start: '10:00', end: '14:00'),
        questionCount: 0,
        proposedTimes: const [],
        messages: [
          RectificationMessage(
            id: 'opening',
            content: 'Chào bạn',
            author: RectificationMessageAuthor.assistant,
            createdAt: DateTime(2026),
          ),
        ],
      );

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) async* {
    const partials = ['Chào', 'Chào bạn,', 'Chào bạn, tôi'];
    for (final partial in partials) {
      yield RectificationMessageTurnEvent(
        RectificationMessage(
          id: 'streaming-reply',
          content: partial,
          author: RectificationMessageAuthor.assistant,
          createdAt: DateTime(2026),
          isStreaming: true,
        ),
      );
    }
    yield RectificationMessageTurnEvent(
      RectificationMessage(
        id: 'streaming-reply',
        content: 'Chào bạn, tôi hiểu rồi.',
        author: RectificationMessageAuthor.assistant,
        createdAt: DateTime(2026),
      ),
    );
  }

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();
}

final class _FailingRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      throw UnimplementedError();

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession?> loadCurrentSession() async => null;

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) {
    throw ApiException.customError(errorMessage: 'boom');
  }

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();
}

/// Wraps a real [IRectificationRepository] to count [sendAnswer] and
/// [startSession] calls, proving the bloc's synchronous in-flight guards
/// block a duplicate rapid submit/start.
final class _CountingRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _CountingRectificationRepository(this._delegate);

  final IRectificationRepository _delegate;
  int sendAnswerCallCount = 0;
  int startSessionCallCount = 0;

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) {
    startSessionCallCount++;
    return _delegate.startSession(
      knownTime: knownTime,
      estimatedWindow: estimatedWindow,
    );
  }

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) {
    sendAnswerCallCount++;
    return _delegate.sendAnswer(sessionId: sessionId, message: message);
  }

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}

/// Delays [IRectificationRepository.apply] until [gate] completes and counts
/// how many times it was actually called, so a widget/bloc test can prove a
/// second, rapid `applyRequested` finds the bloc's `_isApplying` guard still
/// set — mirrors `rectification_qa_screen_test.dart`'s `_GatedRepository`.
final class _GatedApplyRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _GatedApplyRectificationRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;
  int applyCallCount = 0;

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    applyCallCount++;
    await _gate;
    return _delegate.apply(
      sessionId: sessionId,
      proposedTimeId: proposedTimeId,
    );
  }

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) => _delegate.startSession(
    knownTime: knownTime,
    estimatedWindow: estimatedWindow,
  );

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}
