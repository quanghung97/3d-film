// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nominatim_place_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NominatimPlaceResponse _$NominatimPlaceResponseFromJson(
  Map<String, dynamic> json,
) => _NominatimPlaceResponse(
  placeId: (json['place_id'] as num).toInt(),
  displayName: json['display_name'] as String,
  lat: json['lat'] as String,
  lon: json['lon'] as String,
  address:
      json['address'] as Map<String, dynamic>? ?? const <String, dynamic>{},
);
