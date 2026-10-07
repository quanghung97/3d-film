import 'package:json_annotation/json_annotation.dart';

/// What the reader wants a good hour for, the Personalized Calendar's chips.
///
/// Each value is a key into the engine's `MUHURTA_PURPOSE_MATRIX`. Only keys
/// the engine recognises are listed: an unknown key is not rejected, it quietly
/// answers with the purpose-less default windows.
enum MuhurtaPurpose {
  @JsonValue('Contract')
  contract,

  @JsonValue('Construction')
  construction,

  @JsonValue('Business')
  business,

  @JsonValue('Property')
  property;

  /// The chip selected when the Calendar opens.
  static const fallback = MuhurtaPurpose.contract;
}
