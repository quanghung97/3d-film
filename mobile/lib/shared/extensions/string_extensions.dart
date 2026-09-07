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
}
