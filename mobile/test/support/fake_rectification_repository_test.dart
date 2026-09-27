import 'package:flutter_test/flutter_test.dart';
import 'fake_rectification_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';

void main() {
  group('FakeRectificationRepository.startSession', () {
    test('returns a session-started event then the first assistant message, '
        'with the session left in collecting status', () async {
      final repo = FakeRectificationRepository();

      final events = await repo
          .startSession(
            estimatedWindow: const TimeWindow(start: '18:00', end: '22:00'),
          )
          .toList();

      expect(events, hasLength(2));
      final started = events[0] as RectificationSessionStartedTurnEvent;
      expect(started.sessionId, isNotEmpty);

      final first = events[1] as RectificationMessageTurnEvent;
      expect(first.message.author, RectificationMessageAuthor.assistant);
      expect(first.message.content, isNotEmpty);

      final session = await repo.loadCurrentSession();
      expect(session, isNotNull);
      expect(session!.status, RectificationStatus.collecting);
      expect(session.questionCount, 0);
      expect(session.proposedTimes, isEmpty);
    });
  });

  group('FakeRectificationRepository scripted Q&A sequence', () {
    test('answers 1-3 each yield one assistant follow-up message; the '
        'terminal proposal list only appears on the 4th answer, matching the '
        'Figma copy exactly (>=3 answers gate)', () async {
      final repo = FakeRectificationRepository();
      final sessionId = await _startSession(repo);

      for (final turn in [1, 2, 3]) {
        final events = await repo
            .sendAnswer(sessionId: sessionId, message: 'answer $turn')
            .toList();
        expect(
          events,
          everyElement(isA<RectificationMessageTurnEvent>()),
          reason: 'answer $turn must not yet produce a terminal proposal',
        );
      }

      final session = await repo.loadCurrentSession();
      expect(session!.status, RectificationStatus.collecting);
      expect(session.proposedTimes, isEmpty);

      final terminalEvents = await repo
          .sendAnswer(sessionId: sessionId, message: 'answer 4')
          .toList();
      expect(terminalEvents, hasLength(1));
      final proposed =
          terminalEvents.single as RectificationProposedTimesTurnEvent;
      expect(proposed.proposedTimes, hasLength(3));

      final byTime = {
        for (final candidate in proposed.proposedTimes)
          candidate.finalTime: candidate,
      };
      expect(byTime['14:23:00']!.confidenceScore, 90);
      expect(byTime['14:23:00']!.rationale, 'Phương án đang áp dụng');
      expect(byTime['15:07:00']!.confidenceScore, 65);
      expect(byTime['15:07:00']!.rationale, 'Khớp hạn thiên di gia đình');
      expect(byTime['13:45:00']!.confidenceScore, 42);
      expect(byTime['13:45:00']!.rationale, 'Hạn tài lộc lệch');

      final finalSession = await repo.loadCurrentSession();
      expect(finalSession!.status, RectificationStatus.proposed);
      expect(finalSession.proposedTimes, hasLength(3));
    });
  });

  group('FakeRectificationRepository MAX_QUESTIONS cap', () {
    test(
      'rejects a follow-up turn once questionCount reaches ${RectificationConstants.maxQuestions}',
      () async {
        final repo = FakeRectificationRepository();
        final sessionId = await _startSession(repo);

        for (var i = 0; i < RectificationConstants.maxQuestions; i++) {
          await repo.sendAnswer(sessionId: sessionId, message: 'a$i').toList();
        }

        final session = await repo.loadCurrentSession();
        expect(session!.questionCount, RectificationConstants.maxQuestions);

        await expectLater(
          repo
              .sendAnswer(sessionId: sessionId, message: 'one too many')
              .toList(),
          throwsA(
            isA<AppFailure>().having(
              (f) => f.reason,
              'reason',
              AppFailureReason.validationFailed,
            ),
          ),
        );
      },
    );
  });

  group('FakeRectificationRepository.apply', () {
    test(
      'sets status=applied, stamps firstAppliedAt, and sets freeSwapUntil to '
      'the end of day +${RectificationConstants.freeSwapWindowDays}',
      () async {
        final now = DateTime(2026, 9, 19, 10, 30);
        final repo = (FakeRectificationRepository()..clock = () => now);
        final sessionId = await _startSession(repo);
        final proposalId = await _reachProposed(repo, sessionId);

        final applied = await repo.apply(
          sessionId: sessionId,
          proposedTimeId: proposalId,
        );

        expect(applied.status, RectificationStatus.applied);
        expect(applied.selectedTimeId, proposalId);
        expect(applied.firstAppliedAt, now);
        expect(applied.freeSwapUntil, DateTime(2026, 9, 21, 23, 59, 59, 999));
      },
    );

    test('rejects applying a session that is not in Proposed status', () async {
      final repo = FakeRectificationRepository();
      final sessionId = await _startSession(repo);

      await expectLater(
        repo.apply(sessionId: sessionId, proposedTimeId: 'anything'),
        throwsA(
          isA<AppFailure>()
              .having((f) => f.isConflict, 'isConflict', isTrue)
              .having(
                (f) => f.reason,
                'reason',
                AppFailureReason.invalidResourceState,
              ),
        ),
      );
    });
  });

  group('FakeRectificationRepository.swap', () {
    test(
      'swapping inside the free-swap window succeeds without a quota error',
      () async {
        var now = DateTime(2026, 9, 19, 10, 30);
        final repo = (FakeRectificationRepository()..clock = () => now);
        final sessionId = await _startSession(repo);
        final terminal = await _reachProposedEvent(repo, sessionId);
        final firstId = terminal.proposedTimes.first.id;
        final otherId = terminal.proposedTimes[1].id;

        await repo.apply(sessionId: sessionId, proposedTimeId: firstId);

        now = now.add(const Duration(days: 1));
        final swapped = await repo.swap(
          sessionId: sessionId,
          proposedTimeId: otherId,
        );

        expect(swapped.selectedTimeId, otherId);
        expect(swapped.status, RectificationStatus.applied);
        expect(swapped.freeSwapUntil, isNotNull);
      },
    );

    test(
      'swapping outside the free-swap window throws the quota failure',
      () async {
        var now = DateTime(2026, 9, 19, 10, 30);
        final repo = (FakeRectificationRepository()..clock = () => now);
        final sessionId = await _startSession(repo);
        final terminal = await _reachProposedEvent(repo, sessionId);
        final firstId = terminal.proposedTimes.first.id;
        final otherId = terminal.proposedTimes[1].id;

        await repo.apply(sessionId: sessionId, proposedTimeId: firstId);

        now = now.add(const Duration(days: 3));

        await expectLater(
          repo.swap(sessionId: sessionId, proposedTimeId: otherId),
          throwsA(
            isA<AppFailure>().having(
              (f) => f.isQuotaExceeded,
              'isQuotaExceeded',
              isTrue,
            ),
          ),
        );
      },
    );

    test('rejects swapping a session that has not been applied yet', () async {
      final repo = FakeRectificationRepository();
      final sessionId = await _startSession(repo);
      final terminal = await _reachProposedEvent(repo, sessionId);

      await expectLater(
        repo.swap(
          sessionId: sessionId,
          proposedTimeId: terminal.proposedTimes.first.id,
        ),
        throwsA(
          isA<AppFailure>()
              .having((f) => f.isConflict, 'isConflict', isTrue)
              .having(
                (f) => f.reason,
                'reason',
                AppFailureReason.invalidResourceState,
              ),
        ),
      );
    });
  });

  group('FakeRectificationRepository.loadCurrentSession', () {
    test('returns null when no session has been started yet', () async {
      final repo = FakeRectificationRepository();
      expect(await repo.loadCurrentSession(), isNull);
    });
  });
}

Future<String> _startSession(FakeRectificationRepository repo) async {
  final events = await repo
      .startSession(
        estimatedWindow: const TimeWindow(start: '18:00', end: '22:00'),
      )
      .toList();
  return (events.first as RectificationSessionStartedTurnEvent).sessionId;
}

Future<RectificationProposedTimesTurnEvent> _reachProposedEvent(
  FakeRectificationRepository repo,
  String sessionId,
) async {
  for (final turn in [1, 2, 3]) {
    await repo
        .sendAnswer(sessionId: sessionId, message: 'answer $turn')
        .toList();
  }
  final terminalEvents = await repo
      .sendAnswer(sessionId: sessionId, message: 'answer 4')
      .toList();
  return terminalEvents.single as RectificationProposedTimesTurnEvent;
}

Future<String> _reachProposed(
  FakeRectificationRepository repo,
  String sessionId,
) async {
  final event = await _reachProposedEvent(repo, sessionId);
  return event.proposedTimes.first.id;
}
