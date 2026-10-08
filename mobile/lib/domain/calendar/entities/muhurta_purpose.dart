import 'package:json_annotation/json_annotation.dart';

/// What the reader wants a good hour for, the Personalized Calendar's chips.
///
/// Wire keys match the `muhurta` catalog in `public-vedic-sdk`'s README
/// (0.2.3). Unknown keys quietly return purpose-less default windows.
enum MuhurtaPurpose {
  @JsonValue('Contract')
  contract,

  @JsonValue('Construction')
  construction,

  @JsonValue('Business')
  business,

  @JsonValue('Property')
  property,

  @JsonValue('Weddings')
  weddings,

  @JsonValue('Grand opening')
  grandOpening,

  @JsonValue('Long travel')
  longTravel,

  @JsonValue('Litigation')
  litigation,

  @JsonValue('Medical treatment')
  medicalTreatment,

  @JsonValue('Study')
  study,

  @JsonValue('Finance')
  finance,

  @JsonValue('Other')
  other;

  /// The chip selected when the Calendar opens.
  static const fallback = MuhurtaPurpose.contract;
}
