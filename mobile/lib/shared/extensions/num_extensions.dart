/// Formatting extensions on [int] shared across the app.
extension IntExtensions on int {
  /// This int as a 2-digit string: `1` → `"01"`, `12` → `"12"`.
  String get toTwoDigits => toString().padLeft(2, '0');

  int get minToHours => this ~/ 60;

  int get minToMinutes => this % 60;

  /// This many minutes as `HH:mm`, e.g. `90` → `"01:30"`.
  String get toHHMM => '${minToHours.toTwoDigits}:${minToMinutes.toTwoDigits}';
}
