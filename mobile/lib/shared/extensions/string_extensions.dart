/// Common `String?`/`String` helpers shared across the app.
extension NullableStringX on String? {
  /// Parses an optional wire timestamp, including empty protobuf defaults.
  DateTime? get toDateTimeOrNull =>
      this == null ? null : DateTime.tryParse(this!);

  /// True when this is `null` or an empty string (no trim — use
  /// [isNullOrBlank] when whitespace-only should also count as empty).
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// True when this is `null`, empty, or contains only whitespace.
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
}

extension StringX on String {
  /// Uppercases the first character, leaving the rest unchanged:
  /// `"hello world"` → `"Hello world"`. A no-op on an empty string.
  String get capitalizeFirstLetter =>
      isEmpty ? this : this[0].toUpperCase() + substring(1);

  /// Basic email shape check — good enough for client-side form validation,
  /// not a full RFC 5322 validator.
  bool get isValidEmail =>
      RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$').hasMatch(this);

  /// This string cut to at most [maxLength] UTF-16 code units, never between
  /// the two halves of a surrogate pair (an emoji is dropped whole). Within
  /// the limit it is returned unchanged.
  ///
  /// A backend `MaxLength` counts a surrogate pair as one character, so a cut
  /// string always fits a limit of the same number.
  String cutToLength(int maxLength) {
    if (length <= maxLength) return this;
    var end = maxLength;
    if (end > 0) {
      final last = codeUnitAt(end - 1);
      if (last >= 0xD800 && last <= 0xDBFF) end--;
    }
    return substring(0, end);
  }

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
}
