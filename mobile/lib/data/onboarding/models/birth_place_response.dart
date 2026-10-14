import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';

part 'birth_place_response.freezed.dart';
part 'birth_place_response.g.dart';

/// Normalized result for one geocoded birthplace candidate.
@freezed
abstract class BirthPlaceResponse with _$BirthPlaceResponse {
  const factory BirthPlaceResponse({
    /// Stable OpenStreetMap identifier returned as `placeId`.
    required int placeId,

    /// Human-readable place and region label returned as `displayName`.
    required String displayName,

    /// Latitude in decimal degrees used for chart calculation.
    required double latitude,

    /// Longitude in decimal degrees used for chart calculation.
    required double longitude,

    /// IANA timezone derived locally from the candidate's coordinates.
    String? timezone,

    /// Normalized city/town/village name when available.
    String? city,

    /// Country name when available.
    String? country,
  }) = _BirthPlaceResponse;

  factory BirthPlaceResponse.fromJson(Map<String, dynamic> json) =>
      _$BirthPlaceResponseFromJson(json);
}

extension BirthPlaceResponseMapping on BirthPlaceResponse {
  /// Converts the normalized transport model into the onboarding domain value.
  BirthPlaceEntity toEntity() => BirthPlaceEntity(
    placeId: placeId,
    displayName: displayName,
    latitude: latitude,
    longitude: longitude,
    timezone: timezone,
    city: city,
    country: country,
  );
}
