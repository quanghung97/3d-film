import 'package:json_annotation/json_annotation.dart';
import 'package:lat_lng_to_timezone/lat_lng_to_timezone.dart';
import 'package:lifelight/data/onboarding/models/birth_place_response.dart';

part 'photon_search_response.g.dart';

/// Photon GeoJSON collection normalized to usable birthplace candidates.
@JsonSerializable(createToJson: false)
class PhotonSearchResponse {
  const PhotonSearchResponse({required this.features});

  /// Candidates from `features` with valid identifiers, names and coordinates.
  @JsonKey(fromJson: _parsePlaces)
  final List<BirthPlaceResponse> features;

  factory PhotonSearchResponse.fromJson(Map<String, dynamic> json) =>
      _$PhotonSearchResponseFromJson(json);
}

List<BirthPlaceResponse> _parsePlaces(List<dynamic> features) => [
  for (final feature in features) ?_parsePlace(feature),
];

BirthPlaceResponse? _parsePlace(dynamic feature) {
  if (feature is! Map<String, dynamic>) return null;
  final properties = feature['properties'];
  final geometry = feature['geometry'];
  if (properties is! Map<String, dynamic> ||
      geometry is! Map<String, dynamic>) {
    return null;
  }
  final coordinates = geometry['coordinates'];
  final placeId = properties['osm_id'];
  if (placeId is! int || coordinates is! List || coordinates.length < 2) {
    return null;
  }
  final longitude = coordinates[0];
  final latitude = coordinates[1];
  if (longitude is! num ||
      latitude is! num ||
      !longitude.isFinite ||
      !latitude.isFinite ||
      longitude < -180 ||
      longitude > 180 ||
      latitude < -90 ||
      latitude > 90) {
    return null;
  }

  const nameKeys = [
    'name',
    'city',
    'town',
    'village',
    'municipality',
    'hamlet',
  ];
  final name = _firstString(properties, nameKeys);
  if (name == null) return null;
  final city = _firstString(properties, [
    'city',
    'town',
    'village',
    'municipality',
    'hamlet',
    'name',
  ]);
  final country = _firstString(properties, ['country']);
  final displayName = <String>{
    name,
    ?_firstString(properties, ['city']),
    ?_firstString(properties, ['state']),
    ?country,
  }.join(', ');
  final timezone = latLngToTimezoneString(latitude, longitude);
  if (timezone == 'unknown') return null;

  return BirthPlaceResponse(
    placeId: placeId,
    displayName: displayName,
    latitude: latitude.toDouble(),
    longitude: longitude.toDouble(),
    timezone: timezone,
    city: city,
    country: country,
  );
}

String? _firstString(Map<String, dynamic> values, List<String> keys) {
  for (final key in keys) {
    final value = values[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}
