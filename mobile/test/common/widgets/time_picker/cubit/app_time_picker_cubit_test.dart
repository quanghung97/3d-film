import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/time_picker/cubit/app_time_picker_cubit.dart';

void main() {
  test('starts with the supplied canonical time', () {
    final cubit = AppTimePickerCubit();
    addTearDown(cubit.close);

    expect(cubit.state.selectedTime, const TimeOfDay(hour: 16, minute: 0));
  });

  for (final hour in [0, 12, 13, 23]) {
    test('maps hour wheel index $hour directly to the canonical hour', () {
      final cubit = AppTimePickerCubit(
        initialTime: const TimeOfDay(hour: 1, minute: 5),
      );
      addTearDown(cubit.close);

      cubit.selectHour(hour);

      expect(cubit.state.selectedTime, TimeOfDay(hour: hour, minute: 5));
    });
  }

  test('updates the selected minute through the last wheel item', () {
    final cubit = AppTimePickerCubit();
    addTearDown(cubit.close);

    cubit.selectMinute(59);

    expect(cubit.state.selectedTime, const TimeOfDay(hour: 16, minute: 59));
  });

  test('unchanged wheel selections emit nothing', () async {
    final cubit = AppTimePickerCubit();
    addTearDown(cubit.close);
    final states = <AppTimePickerState>[];
    final subscription = cubit.stream.listen(states.add);

    cubit.selectHour(16);
    cubit.selectMinute(0);
    await Future<void>.delayed(Duration.zero);

    expect(states, isEmpty);
    await subscription.cancel();
  });
}
