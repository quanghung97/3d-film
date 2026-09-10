import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/common/widgets/time_picker/cubit/app_time_picker_cubit.dart';

void main() {
  test('derives the period from the supplied canonical time', () {
    final cubit = AppTimePickerCubit();
    addTearDown(cubit.close);

    expect(cubit.state.selectedTime, const TimeOfDay(hour: 16, minute: 0));
    expect(cubit.state.period, AppTimePickerPeriod.pm);
  });

  test('maps the twelfth AM wheel item to midnight', () {
    final cubit = AppTimePickerCubit(
      initialTime: const TimeOfDay(hour: 1, minute: 0),
    );
    addTearDown(cubit.close);

    cubit.selectHour(11);

    expect(cubit.state.selectedTime, const TimeOfDay(hour: 0, minute: 0));
    expect(cubit.state.period, AppTimePickerPeriod.am);
  });

  test('maps the selected hour when changing from AM to PM', () {
    final cubit = AppTimePickerCubit(
      initialTime: const TimeOfDay(hour: 0, minute: 0),
    );
    addTearDown(cubit.close);

    cubit.selectPeriod(AppTimePickerPeriod.pm);

    expect(cubit.state.selectedTime, const TimeOfDay(hour: 12, minute: 0));
    expect(cubit.state.period, AppTimePickerPeriod.pm);
  });

  test('maps the first PM wheel item to one in the afternoon', () {
    final cubit = AppTimePickerCubit(
      initialTime: const TimeOfDay(hour: 12, minute: 0),
    );
    addTearDown(cubit.close);

    cubit.selectHour(0);

    expect(cubit.state.selectedTime, const TimeOfDay(hour: 13, minute: 0));
    expect(cubit.state.period, AppTimePickerPeriod.pm);
  });

  test('updates the selected minute through the last wheel item', () {
    final cubit = AppTimePickerCubit();
    addTearDown(cubit.close);

    cubit.selectMinute(59);

    expect(cubit.state.selectedTime, const TimeOfDay(hour: 16, minute: 59));
  });
}
