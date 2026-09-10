import 'package:flutter/foundation.dart';

/// Stable widget keys for the reusable wheel date picker.
abstract final class AppDatePickerKey {
  static const dayWheel = ValueKey<String>('appDatePicker.dayWheel');
  static const monthWheel = ValueKey<String>('appDatePicker.monthWheel');
  static const yearWheel = ValueKey<String>('appDatePicker.yearWheel');
  static const selectedDay = ValueKey<String>('appDatePicker.selectedDay');
  static const selectedMonth = ValueKey<String>('appDatePicker.selectedMonth');
  static const selectedMonthContainer = ValueKey<String>(
    'appDatePicker.selectedMonthContainer',
  );
  static const selectedYear = ValueKey<String>('appDatePicker.selectedYear');
}
