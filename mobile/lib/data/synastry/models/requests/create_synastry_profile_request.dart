import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';

part 'create_synastry_profile_request.freezed.dart';
part 'create_synastry_profile_request.g.dart';

/// Complete one-step partner birth details for `POST /synastry/profiles`.
@freezed
abstract class CreateSynastryProfileRequest
    with _$CreateSynastryProfileRequest {
  const factory CreateSynastryProfileRequest({
    /// Partner's display name, at most 120 characters.
    required String name,

    /// Birth calendar date in `YYYY-MM-DD`.
    required String birthDate,

    /// Known birth wall-clock time in `HH:mm:ss`.
    required String birthTime,

    /// City selected through the existing onboarding address search.
    required String birthCity,

    /// IANA time zone of the selected birth city.
    required String timezone,

    /// Birth latitude in decimal degrees, between -90 and 90.
    required double latitude,

    /// Birth longitude in decimal degrees, between -180 and 180.
    required double longitude,

    /// Core-vedic accepted partner gender (`male`, `female`, `other`).
    required SynastryProfileGender gender,

    /// Explicit engine system; the server defaults to western if omitted.
    required AstrologyMode astrologyMode,

    /// Only included when [gender] is `other`.
    @JsonKey(includeIfNull: false)
    SynastryProfileOrientation? sexualOrientation,
  }) = _CreateSynastryProfileRequest;

  factory CreateSynastryProfileRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSynastryProfileRequestFromJson(json);
}

extension CreateSynastryProfileRequestMapping on CreateSynastryProfile {
  CreateSynastryProfileRequest toRequest() => CreateSynastryProfileRequest(
    name: name,
    birthDate: birthDate,
    birthTime: birthTime,
    birthCity: birthCity,
    timezone: timezone,
    latitude: latitude,
    longitude: longitude,
    gender: gender,
    sexualOrientation: gender == SynastryProfileGender.other
        ? sexualOrientation
        : null,
    astrologyMode: astrologyMode,
  );
}
