import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Immutable state for the reusable hour/minute wheel picker.
final class AppTimePickerState {
  const AppTimePickerState({required this.selectedTime});

  final TimeOfDay selectedTime;
}

/// Coordinates smooth 24-hour wheel selection for [AppTimePicker].
class AppTimePickerCubit extends Cubit<AppTimePickerState> {
  AppTimePickerCubit({
    TimeOfDay initialTime = const TimeOfDay(hour: 16, minute: 0),
  }) : super(AppTimePickerState(selectedTime: initialTime));

  /// Selects the canonical hour from its zero-based 24-item wheel index.
  void selectHour(int index) {
    assert(
      index >= 0 && index < 24,
      'hour wheel index must be between 0 and 23',
    );
    _updateTime(hour: index);
  }

  /// Selects a minute from its zero-based 60-item wheel index.
  void selectMinute(int index) {
    assert(
      index >= 0 && index < 60,
      'minute wheel index must be between 0 and 59',
    );
    _updateTime(minute: index);
  }

  void _updateTime({int? hour, int? minute}) {
    final nextTime = TimeOfDay(
      hour: hour ?? state.selectedTime.hour,
      minute: minute ?? state.selectedTime.minute,
    );
    if (nextTime == state.selectedTime) return;
    emit(AppTimePickerState(selectedTime: nextTime));
  }
}
