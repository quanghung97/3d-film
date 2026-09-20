import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/rectification/entities/birth_period.dart';
import 'package:lifelight/domain/rectification/entities/birth_time_knowledge_case.dart';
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
    late RectificationScreeningBloc bloc;

    setUp(() {
      bloc = RectificationScreeningBloc();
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
  });
}
