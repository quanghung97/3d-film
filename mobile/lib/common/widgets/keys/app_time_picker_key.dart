import 'package:flutter/foundation.dart';

/// Stable widget keys for the reusable time picker.
abstract final class AppTimePickerKey {
  static const hourWheel = ValueKey<String>('appTimePicker.hourWheel');
  static const minuteWheel = ValueKey<String>('appTimePicker.minuteWheel');
  static const selectedHour = ValueKey<String>('appTimePicker.selectedHour');
  static const selectedMinute = ValueKey<String>(
    'appTimePicker.selectedMinute',
  );
  static const amOption = ValueKey<String>('appTimePicker.amOption');
  static const pmOption = ValueKey<String>('appTimePicker.pmOption');
}
