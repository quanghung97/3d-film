import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';

RectificationScreeningState _range(TimeOfDay start, TimeOfDay end) =>
    RectificationScreeningState(rangeStart: start, rangeEnd: end);

void main() {
  group('RectificationScreeningState range validation', () {
    test('nothing picked: cannot continue and no error is shown', () {
      const state = RectificationScreeningState();

      expect(state.canContinue, isFalse);
      expect(state.hasInvalidRange, isFalse);
    });

    test('only one bound picked: cannot continue, no error yet', () {
      const state = RectificationScreeningState(
        rangeStart: TimeOfDay(hour: 6, minute: 0),
      );

      expect(state.canContinue, isFalse);
      expect(state.hasInvalidRange, isFalse);
    });

    test('a range of up to 4 hours can continue, 4h exactly included', () {
      final within = _range(
        const TimeOfDay(hour: 6, minute: 0),
        const TimeOfDay(hour: 9, minute: 30),
      );
      final exact = _range(
        const TimeOfDay(hour: 6, minute: 0),
        const TimeOfDay(hour: 10, minute: 0),
      );

      expect(within.canContinue, isTrue);
      expect(exact.canContinue, isTrue);
      expect(exact.hasInvalidRange, isFalse);
    });

    test('more than 4 hours is invalid and blocks Continue', () {
      final state = _range(
        const TimeOfDay(hour: 6, minute: 0),
        const TimeOfDay(hour: 10, minute: 1),
      );

      expect(state.hasInvalidRange, isTrue);
      expect(state.canContinue, isFalse);
    });

    test('equal bounds are an empty range and invalid', () {
      final state = _range(
        const TimeOfDay(hour: 6, minute: 0),
        const TimeOfDay(hour: 6, minute: 0),
      );

      expect(state.hasInvalidRange, isTrue);
      expect(state.canContinue, isFalse);
    });

    test('a range may wrap past midnight', () {
      final valid = _range(
        const TimeOfDay(hour: 22, minute: 0),
        const TimeOfDay(hour: 1, minute: 0),
      );
      final tooLong = _range(
        const TimeOfDay(hour: 22, minute: 0),
        const TimeOfDay(hour: 3, minute: 0),
      );

      expect(valid.canContinue, isTrue);
      expect(tooLong.hasInvalidRange, isTrue);
    });

    test('an end before the start wraps to a long range and is invalid', () {
      final state = _range(
        const TimeOfDay(hour: 12, minute: 0),
        const TimeOfDay(hour: 6, minute: 0),
      );

      expect(state.hasInvalidRange, isTrue);
    });
  });

  group('RectificationScreeningBloc', () {
    late RectificationScreeningBloc bloc;

    setUp(() {
      bloc = RectificationScreeningBloc();
    });

    tearDown(() => bloc.close());

    test('range bounds are stored independently', () async {
      bloc.add(
        const RectificationScreeningEvent.rangeStartChanged(
          TimeOfDay(hour: 6, minute: 0),
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.rangeStart, const TimeOfDay(hour: 6, minute: 0));
      expect(bloc.state.rangeEnd, isNull);

      bloc.add(
        const RectificationScreeningEvent.rangeEndChanged(
          TimeOfDay(hour: 9, minute: 0),
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.rangeStart, const TimeOfDay(hour: 6, minute: 0));
      expect(bloc.state.rangeEnd, const TimeOfDay(hour: 9, minute: 0));
      expect(bloc.state.canContinue, isTrue);
    });

    test('the single note toggles and keeps its text', () async {
      bloc.add(const RectificationScreeningEvent.noteToggled());
      await pumpEventQueue();
      expect(bloc.state.noteExpanded, isTrue);

      bloc.add(const RectificationScreeningEvent.noteChanged('mom said noon'));
      await pumpEventQueue();
      expect(bloc.state.note, 'mom said noon');

      bloc.add(const RectificationScreeningEvent.noteToggled());
      await pumpEventQueue();
      expect(bloc.state.noteExpanded, isFalse);
      expect(bloc.state.note, 'mom said noon');
    });
  });
}
