import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/date_picker/cubit/app_date_picker_cubit.dart';

void main() {
  test('clamps the initial date to the selectable range', () {
    final cubit = AppDatePickerCubit(
      initialDate: DateTime(1800, 5, 2),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    addTearDown(cubit.close);

    expect(cubit.state.selectedDate, DateTime(1900));
  });

  test('adjusts an invalid day when the month changes', () {
    final cubit = AppDatePickerCubit(
      initialDate: DateTime(2000, 1, 31),
      lastDate: DateTime(2100, 12, 31),
    );
    addTearDown(cubit.close);

    cubit.selectMonth(1);

    expect(cubit.state.selectedDate, DateTime(2000, 2, 29));
  });

  test('updates the selected day from its wheel index', () {
    final cubit = AppDatePickerCubit(initialDate: DateTime(1996, 7, 16));
    addTearDown(cubit.close);

    cubit.selectDay(16);

    expect(cubit.state.selectedDate, DateTime(1996, 7, 17));
  });

  test('adjusts an invalid day when the year changes', () {
    final cubit = AppDatePickerCubit(
      initialDate: DateTime(2000, 2, 29),
      firstDate: DateTime(1999),
      lastDate: DateTime(2001, 12, 31),
    );
    addTearDown(cubit.close);

    cubit.selectYear(2);

    expect(cubit.state.selectedDate, DateTime(2001, 2, 28));
  });
}
