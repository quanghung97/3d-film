import 'package:json_annotation/json_annotation.dart';

/// Accepted partner gender values (not interchangeable with onboarding's set).
enum SynastryProfileGender {
  @JsonValue('male')
  male,
  @JsonValue('female')
  female,
  @JsonValue('other')
  other,
}

/// Partner orientation is only sent when gender is [SynastryProfileGender.other].
enum SynastryProfileOrientation {
  @JsonValue('gay')
  gay,
  @JsonValue('lesbian')
  lesbian,
  @JsonValue('bisexual')
  bisexual,
  @JsonValue('pansexual')
  pansexual,
  @JsonValue('asexual')
  asexual,
  @JsonValue('other')
  other,
}

enum SynastryProfileStatus {
  @JsonValue('draft')
  draft,
  @JsonValue('active')
  active,
  @JsonValue('locked')
  locked,
}

/// Immutable partner birth record; server may later lock its status.
final class SynastryProfile {
  const SynastryProfile({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.birthTime,
    required this.birthCity,
    required this.timezone,
    required this.latitude,
    required this.longitude,
    required this.gender,
    required this.status,
    required this.createdAt,
    this.sexualOrientation,
  });

  final String id;
  final String name;
  final String birthDate;
  final String birthTime;
  final String birthCity;
  final String timezone;
  final double latitude;
  final double longitude;
  final SynastryProfileGender gender;
  final SynastryProfileOrientation? sexualOrientation;
  final SynastryProfileStatus status;
  final DateTime createdAt;
}

/// Data collected by the one-step creation form.
final class CreateSynastryProfile {
  const CreateSynastryProfile({
    required this.name,
    required this.birthDate,
    required this.birthTime,
    required this.birthCity,
    required this.timezone,
    required this.latitude,
    required this.longitude,
    required this.gender,
    this.sexualOrientation,
  });

  final String name;
  final String birthDate;
  final String birthTime;
  final String birthCity;
  final String timezone;
  final double latitude;
  final double longitude;
  final SynastryProfileGender gender;
  final SynastryProfileOrientation? sexualOrientation;
}
