import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';

/// Wire body for `PATCH /onboarding/birth-time`, which gives a finished
/// onboarding without a verified time its verified chart.
final class BirthTimeCompletionRequest {
  const BirthTimeCompletionRequest._({
    required this.birthTime,
    this.birthCity,
    this.timezone,
    this.birthLatitude,
    this.birthLongitude,
  });

  /// Required `birth_time` in canonical 24-hour `HH:mm:ss`.
  final String birthTime;

  /// Optional `birth_city`; the four place keys are sent together or omitted.
  final String? birthCity;

  /// Optional IANA `timezone` of the birth place.
  final String? timezone;

  /// Optional `birth_latitude` in decimal degrees (−90..90).
  final double? birthLatitude;

  /// Optional `birth_longitude` in decimal degrees (−180..180).
  final double? birthLongitude;

  /// Keeps the place group only when every value is available.
  factory BirthTimeCompletionRequest.fromCompletion(
    BirthTimeCompletion completion,
  ) => completion.hasBirthPlace
      ? BirthTimeCompletionRequest._(
          birthTime: completion.birthTime,
          birthCity: completion.birthCity!.trim(),
          timezone: completion.timezone,
          birthLatitude: completion.birthLatitude,
          birthLongitude: completion.birthLongitude,
        )
      : BirthTimeCompletionRequest._(birthTime: completion.birthTime);

  /// Serializes `birth_time` and, when present, the complete place group.
  Map<String, dynamic> toJson() => {
    'birth_time': birthTime,
    if (birthCity != null) ...{
      'birth_city': birthCity,
      'timezone': timezone,
      'birth_latitude': birthLatitude,
      'birth_longitude': birthLongitude,
    },
  };
}
