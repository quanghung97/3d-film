import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';

part 'nominatim_place_response.freezed.dart';
part 'nominatim_place_response.g.dart';

/// Wire response for one result from the Nominatim `/search` endpoint.
@Freezed(fromJson: true, toJson: false)
abstract class NominatimPlaceResponse with _$NominatimPlaceResponse {
  const factory NominatimPlaceResponse({
    /// Stable OSM identifier for the matching place.
    @JsonKey(name: 'place_id') required int placeId,

    /// Human-readable localized place label.
    @JsonKey(name: 'display_name') required String displayName,

    /// Latitude represented as a decimal string by Nominatim.
    required String lat,

    /// Longitude represented as a decimal string by Nominatim.
    required String lon,

    /// Address hierarchy returned when `addressdetails=1` is requested.
    @Default(<String, dynamic>{}) Map<String, dynamic> address,
  }) = _NominatimPlaceResponse;

  factory NominatimPlaceResponse.fromJson(Map<String, dynamic> json) =>
      _$NominatimPlaceResponseFromJson(json);
}

extension NominatimPlaceResponseMapping on NominatimPlaceResponse {
  /// Maps the wire response to the pure-domain birthplace value.
  BirthPlaceEntity toEntity() => BirthPlaceEntity(
    placeId: placeId,
    displayName: displayName,
    latitude: double.parse(lat),
    longitude: double.parse(lon),
    city: _firstString(address, const ['city', 'town', 'village']),
    country: _firstString(address, const ['country']),
  );

  String? _firstString(Map<String, dynamic> values, List<String> keys) {
    for (final key in keys) {
      final value = values[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }
}
