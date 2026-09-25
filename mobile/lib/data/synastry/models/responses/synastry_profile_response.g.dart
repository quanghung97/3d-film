// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'synastry_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SynastryProfileResponse _$SynastryProfileResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryProfileResponse(
  id: json['id'] as String,
  name: json['name'] as String,
  birthDate: json['birthDate'] as String,
  birthTime: json['birthTime'] as String,
  birthCity: json['birthCity'] as String,
  timezone: json['timezone'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  gender: $enumDecode(_$SynastryProfileGenderEnumMap, json['gender']),
  status: $enumDecode(_$SynastryProfileStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  sexualOrientation: $enumDecodeNullable(
    _$SynastryProfileOrientationEnumMap,
    json['sexualOrientation'],
  ),
  astrologyMode: $enumDecodeNullable(
    _$AstrologyModeEnumMap,
    json['astrologyMode'],
  ),
);

Map<String, dynamic> _$SynastryProfileResponseToJson(
  _SynastryProfileResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'birthDate': instance.birthDate,
  'birthTime': instance.birthTime,
  'birthCity': instance.birthCity,
  'timezone': instance.timezone,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'gender': _$SynastryProfileGenderEnumMap[instance.gender]!,
  'status': _$SynastryProfileStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'sexualOrientation':
      _$SynastryProfileOrientationEnumMap[instance.sexualOrientation],
  'astrologyMode': _$AstrologyModeEnumMap[instance.astrologyMode],
};

const _$SynastryProfileGenderEnumMap = {
  SynastryProfileGender.male: 'male',
  SynastryProfileGender.female: 'female',
  SynastryProfileGender.other: 'other',
};

const _$SynastryProfileStatusEnumMap = {
  SynastryProfileStatus.draft: 'draft',
  SynastryProfileStatus.active: 'active',
  SynastryProfileStatus.locked: 'locked',
};

const _$SynastryProfileOrientationEnumMap = {
  SynastryProfileOrientation.gay: 'gay',
  SynastryProfileOrientation.lesbian: 'lesbian',
  SynastryProfileOrientation.bisexual: 'bisexual',
  SynastryProfileOrientation.pansexual: 'pansexual',
  SynastryProfileOrientation.asexual: 'asexual',
  SynastryProfileOrientation.other: 'other',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
