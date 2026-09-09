import 'package:flutter/foundation.dart';

/// Test keys for [AppInput] (`lib/common/widgets/input/app_input.dart`).
abstract final class AppInputKey {
  /// The editable text field.
  static const field = ValueKey<String>('common.appInput.field');

  /// The trailing calendar/clock affordance, when the type has one.
  static const trailingIcon = ValueKey<String>('common.appInput.trailingIcon');

  /// The "n/max characters" counter shown under a multi-line field.
  static const counter = ValueKey<String>('common.appInput.counter');
}
