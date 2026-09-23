// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'birth_place_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BirthPlaceResponse _$BirthPlaceResponseFromJson(Map<String, dynamic> json) =>
    _BirthPlaceResponse(
      placeId: (json['placeId'] as num).toInt(),
      displayName: json['displayName'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timezone: json['timezone'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
    );

Map<String, dynamic> _$BirthPlaceResponseToJson(_BirthPlaceResponse instance) =>
    <String, dynamic>{
      'placeId': instance.placeId,
      'displayName': instance.displayName,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'timezone': instance.timezone,
      'city': instance.city,
      'country': instance.country,
    };
