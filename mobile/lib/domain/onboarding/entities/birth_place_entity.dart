import 'package:freezed_annotation/freezed_annotation.dart';

part 'birth_place_entity.freezed.dart';

/// A city selected as the birthplace for the birth chart.
@freezed
abstract class BirthPlaceEntity with _$BirthPlaceEntity {
  const factory BirthPlaceEntity({
    /// Stable OSM place identifier.
    required int placeId,

    /// Localized display label returned by the geocoder.
    required String displayName,

    /// Latitude used to calculate the birth chart.
    required double latitude,

    /// Longitude used to calculate the birth chart.
    required double longitude,

    /// IANA timezone resolved from this candidate's coordinates when available.
    String? timezone,

    /// Normalized city/town/village name when supplied by the geocoder.
    String? city,

    /// Country name when supplied by the geocoder.
    String? country,
  }) = _BirthPlaceEntity;
}
