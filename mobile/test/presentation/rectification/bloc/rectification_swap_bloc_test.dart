import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';

import '../../../support/fake_rectification_repository.dart';

void main() {
  group('RectificationSwapBloc', () {
    late FakeRectificationRepository repository;

    setUp(() => repository = FakeRectificationRepository());

    /// Runs the fake repository's fixed four-answer script to a terminal
    /// result, then applies the top candidate so the returned session id
    /// is Applied — the only state [RectificationSwapBloc] accepts.
    Future<String> startAppliedSession() async {
      String? sessionId;
      await for (final event in repository.startSession(
        estimatedWindow: const TimeWindow(start: '10:00', end: '14:00'),
      )) {
        if (event is RectificationSessionStartedTurnEvent) {
          sessionId = event.sessionId;
        }
      }
      for (final answer in ['a', 'b', 'c', 'd']) {
        await for (final _ in repository.sendAnswer(
          sessionId: sessionId!,
          message: answer,
        )) {}
      }
      final session = await repository.apply(
        sessionId: sessionId!,
        proposedTimeId: 'proposal-1',
      );
      return session.id;
    }

    test('started loads the applied session with its candidates and current '
        'selection', () async {
      final sessionId = await startAppliedSession();
      final bloc = RectificationSwapBloc(repository);
      addTearDown(bloc.close);

      bloc.add(RectificationSwapEvent.started(sessionId));
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.proposedTimes, hasLength(3));
      expect(bloc.state.selectedTimeId, 'proposal-1');
    });

    test('started surfaces a failure for an unknown session id', () async {
      final bloc = RectificationSwapBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const RectificationSwapEvent.started('missing-session'));
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.failure);
      expect(bloc.state.error, isNotNull);
    });

    test('started surfaces a failure for a session that is not yet Applied', (
      // A Collecting session (never applied) must not be treated as a valid
      // swap-screen target.
    ) async {
      String? sessionId;
      await for (final event in repository.startSession(
        estimatedWindow: const TimeWindow(start: '10:00', end: '14:00'),
      )) {
        if (event is RectificationSessionStartedTurnEvent) {
          sessionId = event.sessionId;
        }
      }
      final bloc = RectificationSwapBloc(repository);
      addTearDown(bloc.close);

      bloc.add(RectificationSwapEvent.started(sessionId!));
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.failure);
    });

    test('optionSelected changes the local selection without calling the '
        'repository', () async {
      final sessionId = await startAppliedSession();
      final bloc = RectificationSwapBloc(repository);
      addTearDown(bloc.close);
      bloc.add(RectificationSwapEvent.started(sessionId));
      await pumpEventQueue();

      bloc.add(const RectificationSwapEvent.optionSelected('proposal-2'));
      await pumpEventQueue();

      expect(bloc.state.selectedTimeId, 'proposal-2');
      // The backend selection is untouched until applyRequested commits it.
      expect(
        (await repository.loadCurrentSession())!.selectedTimeId,
        'proposal-1',
      );
    });

    test('applyRequested commits the locally selected proposal inside the '
        'free-swap window (REQ-RECT-003)', () async {
      final sessionId = await startAppliedSession();
      final bloc = RectificationSwapBloc(repository);
      addTearDown(bloc.close);
      bloc.add(RectificationSwapEvent.started(sessionId));
      await pumpEventQueue();

      bloc
        ..add(const RectificationSwapEvent.optionSelected('proposal-2'))
        ..add(const RectificationSwapEvent.applyRequested());
      await pumpEventQueue();

      expect(bloc.state.applyStatus, AppBlocStatus.success);
      expect(bloc.state.session!.selectedTimeId, 'proposal-2');
    });

    test('applyRequested surfaces the typed quota failure outside the '
        'free-swap window', () async {
      final sessionId = await startAppliedSession();
      repository.clock = () => DateTime(2100);
      final bloc = RectificationSwapBloc(repository);
      addTearDown(bloc.close);
      bloc.add(RectificationSwapEvent.started(sessionId));
      await pumpEventQueue();

      bloc
        ..add(const RectificationSwapEvent.optionSelected('proposal-2'))
        ..add(const RectificationSwapEvent.applyRequested());
      await pumpEventQueue();

      expect(bloc.state.applyStatus, AppBlocStatus.failure);
      expect(bloc.state.error, isNotNull);
      expect(bloc.state.error!.isRateLimited, isTrue);
    });

    test('a second rapid applyRequested does not apply twice while the '
        'first is still in flight', () async {
      final sessionId = await startAppliedSession();
      final gate = Completer<void>();
      final gatedRepository = _GatedSwapRectificationRepository(
        repository,
        gate.future,
      );
      final bloc = RectificationSwapBloc(gatedRepository);
      addTearDown(bloc.close);
      bloc.add(RectificationSwapEvent.started(sessionId));
      await pumpEventQueue();

      bloc
        ..add(const RectificationSwapEvent.optionSelected('proposal-2'))
        ..add(const RectificationSwapEvent.applyRequested())
        ..add(const RectificationSwapEvent.applyRequested());
      await pumpEventQueue();

      expect(
        bloc.state.applyStatus,
        AppBlocStatus.loading,
        reason: 'the first apply must still be pending behind the gate',
      );
      expect(gatedRepository.swapCallCount, 1);

      gate.complete();
      await pumpEventQueue();

      expect(bloc.state.applyStatus, AppBlocStatus.success);
      expect(gatedRepository.swapCallCount, 1);
    });
  });
}

/// Delays [IRectificationRepository.swap] until [gate] completes and counts
/// calls, proving the bloc's `_isApplying` guard blocks a duplicate rapid
/// apply — mirrors `rectification_qa_bloc_test.dart`'s
/// `_GatedApplyRectificationRepository`.
final class _GatedSwapRectificationRepository
    implements IRectificationRepository {
  @override
  Future<RectificationRecommendation> loadRecommendation() =>
      _delegate.loadRecommendation();

  _GatedSwapRectificationRepository(this._delegate, this._gate);

  final IRectificationRepository _delegate;
  final Future<void> _gate;
  int swapCallCount = 0;

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    swapCallCount++;
    await _gate;
    return _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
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
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.apply(sessionId: sessionId, proposedTimeId: proposedTimeId);

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      _delegate.loadCurrentSession();
}
