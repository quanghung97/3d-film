import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Immutable date-picker state.
final class AppDatePickerState {
  const AppDatePickerState({
    required this.firstDate,
    required this.lastDate,
    required this.years,
    required this.selectedDate,
  });

  /// Creates the initial state from the picker's date bounds and selection.
  factory AppDatePickerState.initial({
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    final normalizedFirstDate = _dateOnly(firstDate ?? DateTime(1900));
    final normalizedLastDate = _dateOnly(lastDate ?? DateTime.now());
    assert(
      !normalizedFirstDate.isAfter(normalizedLastDate),
      'firstDate must not be after lastDate',
    );
    final years = List<int>.generate(
      normalizedLastDate.year - normalizedFirstDate.year + 1,
      (index) => normalizedFirstDate.year + index,
    );
    final selectedDate = _clampDate(
      _dateOnly(initialDate ?? DateTime(1996, 7, 16)),
      normalizedFirstDate,
      normalizedLastDate,
    );

    return AppDatePickerState(
      firstDate: normalizedFirstDate,
      lastDate: normalizedLastDate,
      years: List<int>.unmodifiable(years),
      selectedDate: selectedDate,
    );
  }

  /// Inclusive lower bound for the selectable date range.
  final DateTime firstDate;

  /// Inclusive upper bound for the selectable date range.
  final DateTime lastDate;

  /// Years rendered by the year wheel.
  final List<int> years;

  /// Date currently selected by the picker.
  final DateTime selectedDate;

  /// Returns this state with a different selected date.
  AppDatePickerState copyWith({DateTime? selectedDate}) => AppDatePickerState(
    firstDate: firstDate,
    lastDate: lastDate,
    years: years,
    selectedDate: selectedDate ?? this.selectedDate,
  );
}

/// Coordinates date selection for [AppDatePicker].
class AppDatePickerCubit extends Cubit<AppDatePickerState> {
  AppDatePickerCubit({
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) : super(
         AppDatePickerState.initial(
           initialDate: initialDate,
           firstDate: firstDate,
           lastDate: lastDate,
         ),
       );

  /// Selects a day by its zero-based wheel index.
  void selectDay(int index) {
    _updateDate(day: index + 1);
  }

  /// Selects a month by its zero-based wheel index.
  void selectMonth(int index) {
    final month = index + 1;
    final day = math.min(
      state.selectedDate.day,
      DateUtils.getDaysInMonth(state.selectedDate.year, month),
    );
    _updateDate(month: month, day: day);
  }

  /// Selects a year by its zero-based wheel index.
  void selectYear(int index) {
    final year = state.years[index];
    final day = math.min(
      state.selectedDate.day,
      DateUtils.getDaysInMonth(year, state.selectedDate.month),
    );
    _updateDate(year: year, day: day);
  }

  void _updateDate({int? year, int? month, int? day}) {
    final nextDate = _clampDate(
      DateTime(
        year ?? state.selectedDate.year,
        month ?? state.selectedDate.month,
        day ?? state.selectedDate.day,
      ),
      state.firstDate,
      state.lastDate,
    );
    if (nextDate == state.selectedDate) return;

    emit(state.copyWith(selectedDate: nextDate));
  }
}

DateTime _clampDate(DateTime value, DateTime firstDate, DateTime lastDate) {
  if (value.isBefore(firstDate)) return firstDate;
  if (value.isAfter(lastDate)) return lastDate;
  return value;
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);
