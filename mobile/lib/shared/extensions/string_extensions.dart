/// Common `String?`/`String` helpers shared across the app.
extension NullableStringX on String? {
  /// True when this is `null` or an empty string (no trim — use
  /// [isNullOrBlank] when whitespace-only should also count as empty).
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// True when this is `null`, empty, or contains only whitespace.
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
}

extension StringX on String {
  /// Uppercases the first character, leaving the rest unchanged:
  /// `"hello world"` → `"Hello world"`. A no-op on an empty string.
  String get capitalize =>
      isEmpty ? this : this[0].toUpperCase() + substring(1);

  /// Basic email shape check — good enough for client-side form validation,
  /// not a full RFC 5322 validator.
  bool get isValidEmail =>
      RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$').hasMatch(this);

  /// Parses a `YYYY-MM-DD` wire date (e.g. a rectification session's
  /// `freeSwapUntil`) into the last instant of that day, device-local.
  /// Throws [FormatException] for a malformed date.
  DateTime toEndOfLocalDayFromYMD() {
    final parts = split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid YYYY-MM-DD date: $this');
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      throw FormatException('Invalid YYYY-MM-DD date: $this');
    }
    return DateTime(year, month, day, 23, 59, 59, 999);
  }

  /// Parses a `YYYY-MM-DD` wire date (e.g. a rectification recommendation's
  /// `proResetIn`) into the first instant of that day, device-local.
  ///
  /// The start of the day, unlike [toEndOfLocalDayFromYMD]'s last instant,
  /// because these dates mark when something *becomes* available rather
  /// than the final day it remains so.
  /// Throws [FormatException] for a malformed date.
  DateTime toStartOfLocalDayFromYMD() {
    final parts = split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid YYYY-MM-DD date: $this');
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      throw FormatException('Invalid YYYY-MM-DD date: $this');
    }
    return DateTime(year, month, day);
  }
}
