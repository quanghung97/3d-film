/// Natal data a finished onboarding without a verified birth time (legacy
/// journal access) supplies before Film and Life Map can use its chart.
final class BirthTimeCompletion {
  const BirthTimeCompletion({
    required this.birthTime,
    this.birthCity,
    this.timezone,
    this.birthLatitude,
    this.birthLongitude,
  });

  /// Exact wall-clock birth time in canonical `HH:mm:ss`.
  final String birthTime;

  /// Birth city, sent only together with the other three place values.
  final String? birthCity;

  /// IANA time zone of the birth place.
  final String? timezone;

  /// Decimal-degree latitude of the birth place.
  final double? birthLatitude;

  /// Decimal-degree longitude of the birth place.
  final double? birthLongitude;

  /// Whether all four place values are present and should be submitted.
  bool get hasBirthPlace =>
      birthCity?.trim().isNotEmpty == true &&
      timezone?.trim().isNotEmpty == true &&
      birthLatitude != null &&
      birthLongitude != null;
}
