import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/rectification/repositories/fake_rectification_repository.dart';
import 'package:lifelight/domain/rectification/entities/birth_period.dart';
import 'package:lifelight/domain/rectification/entities/birth_time_knowledge_case.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';

void main() {
  group('RectificationScreeningState derived getters', () {
    test('nothing resolved by default: chips shown, picker hidden, cannot '
        'continue', () {
      const state = RectificationScreeningState();

      expect(state.showsTimePicker, isFalse);
      expect(state.showsPeriodChips, isTrue);
      expect(state.canContinue, isFalse);
    });

    test('knownTime shows the picker and hides period chips; needs a '
        'picked time to continue', () {
      const selected = RectificationScreeningState(
        selectedCase: BirthTimeKnowledgeCase.knownTime,
      );
      expect(selected.showsTimePicker, isTrue);
      expect(selected.showsPeriodChips, isFalse);
      expect(selected.canContinue, isFalse);

      final withTime = selected.copyWith(
        pickedTime: const TimeOfDay(hour: 9, minute: 30),
      );
      expect(withTime.canContinue, isTrue);
    });

    test('estimatedWindow and unknown keep chips visible and need a period '
        'to continue', () {
      for (final knowledge in [
        BirthTimeKnowledgeCase.estimatedWindow,
        BirthTimeKnowledgeCase.unknown,
      ]) {
        final state = RectificationScreeningState(selectedCase: knowledge);
        expect(state.showsTimePicker, isFalse);
        expect(state.showsPeriodChips, isTrue);
        expect(state.canContinue, isFalse);

        final withPeriod = state.copyWith(selectedPeriod: BirthPeriod.morning);
        expect(withPeriod.canContinue, isTrue);
      }
    });
  });

  group('RectificationScreeningBloc', () {
    late FakeRectificationRepository repository;
    late RectificationScreeningBloc bloc;

    setUp(() {
      repository = FakeRectificationRepository();
      bloc = RectificationScreeningBloc(repository);
    });

    tearDown(() => bloc.close());

    test('selecting a case clears the other case\'s stale selection', () async {
      bloc
        ..add(
          const RectificationScreeningEvent.periodSelected(BirthPeriod.evening),
        )
        ..add(
          const RectificationScreeningEvent.caseSelected(
            BirthTimeKnowledgeCase.estimatedWindow,
          ),
        );
      await pumpEventQueue();
      expect(bloc.state.selectedPeriod, BirthPeriod.evening);

      bloc.add(
        const RectificationScreeningEvent.caseSelected(
          BirthTimeKnowledgeCase.knownTime,
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.selectedCase, BirthTimeKnowledgeCase.knownTime);
      expect(
        bloc.state.selectedPeriod,
        isNull,
        reason: 'switching to knownTime must drop the stale period pick',
      );

      bloc.add(
        const RectificationScreeningEvent.timeChanged(
          TimeOfDay(hour: 8, minute: 0),
        ),
      );
      await pumpEventQueue();

      bloc.add(
        const RectificationScreeningEvent.caseSelected(
          BirthTimeKnowledgeCase.unknown,
        ),
      );
      await pumpEventQueue();
      expect(
        bloc.state.pickedTime,
        isNull,
        reason: 'switching away from knownTime must drop the stale time',
      );
    });

    test('each note toggles independently', () async {
      bloc.add(const RectificationScreeningEvent.caseNoteToggled());
      await pumpEventQueue();
      expect(bloc.state.caseNoteExpanded, isTrue);
      expect(bloc.state.periodNoteExpanded, isFalse);

      bloc.add(const RectificationScreeningEvent.periodNoteToggled());
      await pumpEventQueue();
      expect(bloc.state.caseNoteExpanded, isTrue);
      expect(bloc.state.periodNoteExpanded, isTrue);

      bloc.add(
        const RectificationScreeningEvent.caseNoteChanged('mom said noon'),
      );
      bloc.add(
        const RectificationScreeningEvent.periodNoteChanged('felt sunny'),
      );
      await pumpEventQueue();
      expect(bloc.state.caseNote, 'mom said noon');
      expect(bloc.state.periodNote, 'felt sunny');
    });

    test('continueRequested is a no-op while nothing is resolved', () async {
      bloc.add(const RectificationScreeningEvent.continueRequested());
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.initial);
    });

    test('continueRequested with a knownTime case starts the session and '
        'captures the session id', () async {
      bloc
        ..add(
          const RectificationScreeningEvent.caseSelected(
            BirthTimeKnowledgeCase.knownTime,
          ),
        )
        ..add(
          const RectificationScreeningEvent.timeChanged(
            TimeOfDay(hour: 9, minute: 30),
          ),
        );
      await pumpEventQueue();

      bloc.add(const RectificationScreeningEvent.continueRequested());
      await pumpEventQueue();

      expect(bloc.state.status, AppBlocStatus.success);
      expect(bloc.state.sessionId, isNotNull);
    });

    test(
      'continueRequested with an estimatedWindow case starts the session',
      () async {
        bloc
          ..add(
            const RectificationScreeningEvent.caseSelected(
              BirthTimeKnowledgeCase.estimatedWindow,
            ),
          )
          ..add(
            const RectificationScreeningEvent.periodSelected(
              BirthPeriod.evening,
            ),
          );
        await pumpEventQueue();

        bloc.add(const RectificationScreeningEvent.continueRequested());
        await pumpEventQueue();

        expect(bloc.state.status, AppBlocStatus.success);
        expect(bloc.state.sessionId, isNotNull);
      },
    );

    test('continueRequested surfaces a repository failure', () async {
      final failingBloc = RectificationScreeningBloc(
        _FailingRectificationRepository(),
      );
      addTearDown(failingBloc.close);

      failingBloc
        ..add(
          const RectificationScreeningEvent.caseSelected(
            BirthTimeKnowledgeCase.knownTime,
          ),
        )
        ..add(
          const RectificationScreeningEvent.timeChanged(
            TimeOfDay(hour: 9, minute: 30),
          ),
        );
      await pumpEventQueue();

      failingBloc.add(const RectificationScreeningEvent.continueRequested());
      await pumpEventQueue();

      expect(failingBloc.state.status, AppBlocStatus.failure);
      expect(failingBloc.state.error, isNotNull);
    });

    test('a second rapid continueRequested does not start a second session '
        'while the first is still submitting', () async {
      final countingRepository = _CountingRectificationRepository(repository);
      final countingBloc = RectificationScreeningBloc(countingRepository);
      addTearDown(countingBloc.close);

      countingBloc
        ..add(
          const RectificationScreeningEvent.caseSelected(
            BirthTimeKnowledgeCase.estimatedWindow,
          ),
        )
        ..add(
          const RectificationScreeningEvent.periodSelected(BirthPeriod.morning),
        );
      await pumpEventQueue();

      countingBloc
        ..add(const RectificationScreeningEvent.continueRequested())
        ..add(const RectificationScreeningEvent.continueRequested());
      await pumpEventQueue();

      expect(countingRepository.startSessionCallCount, 1);
      expect(countingBloc.state.status, AppBlocStatus.success);
    });
  });
}

final class _FailingRectificationRepository
    implements IRectificationRepository {
  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) {
    throw ApiException.customError(errorMessage: 'boom');
  }

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession?> loadCurrentSession() =>
      throw UnimplementedError();

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => throw UnimplementedError();

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => throw UnimplementedError();
}

/// Wraps a real [IRectificationRepository] to count [startSession] calls,
/// proving the bloc's `isSubmitting` guard blocks a duplicate rapid submit.
final class _CountingRectificationRepository
    implements IRectificationRepository {
  _CountingRectificationRepository(this._delegate);

  final IRectificationRepository _delegate;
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
  }) => _delegate.sendAnswer(sessionId: sessionId, message: message);

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) => _delegate.swap(sessionId: sessionId, proposedTimeId: proposedTimeId);
}
