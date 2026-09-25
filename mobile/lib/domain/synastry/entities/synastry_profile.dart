import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';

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
    this.astrologyMode = AstrologyMode.western,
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

  /// Engine system the partner was created under. Response mapping resolves
  /// an absent wire value to `western`, the server's own default, so this is
  /// never left ambiguous for consumers.
  final AstrologyMode astrologyMode;

  factory SynastryProfile.empty() {
    return SynastryProfile(
      id: '',
      name: '',
      birthDate: '',
      birthTime: '',
      birthCity: '',
      timezone: '',
      latitude: 0.0,
      longitude: 0.0,
      gender: SynastryProfileGender.other,
      status: SynastryProfileStatus.draft,
      createdAt: DateTime.now(),
    );
  }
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
    this.astrologyMode = AstrologyMode.western,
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

  /// Engine system the reading uses; matches the server's own default when
  /// the caller does not have a more specific choice to send.
  final AstrologyMode astrologyMode;
}
