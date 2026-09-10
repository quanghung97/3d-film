import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';

/// Immutable state for the reusable hour/minute wheel picker.
final class AppTimePickerState {
  const AppTimePickerState({required this.selectedTime, required this.period});

  final TimeOfDay selectedTime;
  final AppTimePickerPeriod period;

  AppTimePickerState copyWith({
    TimeOfDay? selectedTime,
    AppTimePickerPeriod? period,
  }) => AppTimePickerState(
    selectedTime: selectedTime ?? this.selectedTime,
    period: period ?? this.period,
  );
}

/// Coordinates smooth wheel selection for [AppTimePicker].
class AppTimePickerCubit extends Cubit<AppTimePickerState> {
  AppTimePickerCubit({
    TimeOfDay initialTime = const TimeOfDay(hour: 16, minute: 0),
  }) : super(
         AppTimePickerState(
           selectedTime: initialTime,
           period: AppTimePickerPeriod.fromHour(initialTime.hour),
         ),
       );

  /// Selects an hour from its zero-based 12-item wheel index.
  void selectHour(int index) {
    assert(
      index >= 0 && index < 12,
      'hour wheel index must be between 0 and 11',
    );
    _updateTime(hour: state.period.canonicalHourFor(index + 1));
  }

  /// Selects a minute from its zero-based 60-item wheel index.
  void selectMinute(int index) {
    assert(
      index >= 0 && index < 60,
      'minute wheel index must be between 0 and 59',
    );
    _updateTime(minute: index);
  }

  void selectPeriod(AppTimePickerPeriod period) {
    if (period == state.period) return;
    final displayHour = AppTimePickerPeriod.displayHourFor(
      state.selectedTime.hour,
    );
    emit(
      state.copyWith(
        selectedTime: TimeOfDay(
          hour: period.canonicalHourFor(displayHour),
          minute: state.selectedTime.minute,
        ),
        period: period,
      ),
    );
  }

  void _updateTime({int? hour, int? minute}) {
    final nextTime = TimeOfDay(
      hour: hour ?? state.selectedTime.hour,
      minute: minute ?? state.selectedTime.minute,
    );
    if (nextTime == state.selectedTime) return;
    emit(state.copyWith(selectedTime: nextTime));
  }
}
