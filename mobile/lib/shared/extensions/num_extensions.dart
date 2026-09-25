import 'dart:ui';

/// Formatting extensions on [int] shared across the app.
extension IntExtensions on int {
  /// This int as a 2-digit string: `1` → `"01"`, `12` → `"12"`.
  String get toTwoDigits => toString().padLeft(2, '0');

  int get minToHours => this ~/ 60;

  int get minToMinutes => this % 60;

  /// This many minutes as `HH:mm`, e.g. `90` → `"01:30"`.
  String get toHHMM => '${minToHours.toTwoDigits}:${minToMinutes.toTwoDigits}';

  /// This number as an ordinal in [locale]: `3` → `"3rd"` in English, `"3"`
  /// in Vietnamese (where the ordinal marker is the preceding word `thứ`).
  ///
  /// Lives here rather than in an ARB message because `gen_l10n` does not
  /// support ICU `selectordinal`, and rather than at a call site because
  /// naive `'${n}th'` interpolation produces `"3th"`.
  String toLocalizedOrdinal({required Locale locale}) {
    if (locale.languageCode != 'en') return toString();

    // 11, 12 and 13 take "th" despite ending in 1, 2 and 3.
    final isTeen = this % 100 >= 11 && this % 100 <= 13;
    final suffix = isTeen
        ? 'th'
        : switch (this % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    return '$this$suffix';
  }
}

/// Formatting extensions on [double] shared across the app.
extension DoubleExtensions on double {
  /// This value as a one-decimal degree label: `1.3` → `"1.3°"`.
  String get toDegreesLabel => '${toStringAsFixed(1)}°';
}

/// Formatting extensions on [num] shared across the app.
extension NumExtensions on num {
  /// This value with no trailing `.0` for a whole number: `4.0` → `"4"`,
  /// `0.5` → `"0.5"`. Used for backend values typed `num` because fractional
  /// values are real (e.g. Ashta Koota factor scores), so a whole-number
  /// value that decodes as a `double` must not render differently from the
  /// same value decoded as an `int`.
  String get toCompactLabel =>
      this == truncate() ? truncate().toString() : toString();
}
