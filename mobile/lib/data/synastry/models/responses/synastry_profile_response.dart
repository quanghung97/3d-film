import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';

part 'synastry_profile_response.freezed.dart';
part 'synastry_profile_response.g.dart';

@freezed
abstract class SynastryProfileResponse with _$SynastryProfileResponse {
  const factory SynastryProfileResponse({
    /// Stable identifier assigned by the backend.
    required String id,

    /// Partner's user-facing name.
    required String name,

    /// Date at the place of birth in `YYYY-MM-DD`.
    required String birthDate,

    /// Required known birth wall-clock time in `HH:mm:ss`.
    required String birthTime,

    /// Selected birth city.
    required String birthCity,

    /// IANA timezone at the city of birth.
    required String timezone,

    /// Latitude of the birth city, decimal degrees.
    required double latitude,

    /// Longitude of the birth city, decimal degrees.
    required double longitude,

    /// Gender accepted by the partner engine; unknown values fail fast.
    required SynastryProfileGender gender,

    /// Lock status after Pro loss, or active/draft otherwise; unknown status
    /// values fail closed.
    required SynastryProfileStatus status,

    /// Backend creation timestamp in ISO-8601.
    required DateTime createdAt,

    /// Orientation, if supplied for gender `other`; unknown non-null values
    /// fail fast.
    SynastryProfileOrientation? sexualOrientation,

    /// Engine system the partner was created under. Absent on a response
    /// from a backend that predates this field; the server itself treats
    /// that omission as `western`. Unknown non-null values fail fast.
    AstrologyMode? astrologyMode,
  }) = _SynastryProfileResponse;

  factory SynastryProfileResponse.fromJson(Map<String, dynamic> json) =>
      _$SynastryProfileResponseFromJson(json);
}

extension SynastryProfileResponseMapping on SynastryProfileResponse {
  SynastryProfile toEntity() => SynastryProfile(
    id: id,
    name: name,
    birthDate: birthDate,
    birthTime: birthTime,
    birthCity: birthCity,
    timezone: timezone,
    latitude: latitude,
    longitude: longitude,
    gender: gender,
    sexualOrientation: sexualOrientation,
    status: status,
    createdAt: createdAt,
    // The server itself defaults an omitted mode to western; resolve that
    // here so the entity never carries an ambiguous null.
    astrologyMode: astrologyMode ?? AstrologyMode.western,
  );
}
