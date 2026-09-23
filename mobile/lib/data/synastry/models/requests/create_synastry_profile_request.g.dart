// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_synastry_profile_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateSynastryProfileRequest _$CreateSynastryProfileRequestFromJson(
  Map<String, dynamic> json,
) => _CreateSynastryProfileRequest(
  name: json['name'] as String,
  birthDate: json['birthDate'] as String,
  birthTime: json['birthTime'] as String,
  birthCity: json['birthCity'] as String,
  timezone: json['timezone'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  gender: $enumDecode(_$SynastryProfileGenderEnumMap, json['gender']),
  sexualOrientation: $enumDecodeNullable(
    _$SynastryProfileOrientationEnumMap,
    json['sexualOrientation'],
  ),
);

Map<String, dynamic> _$CreateSynastryProfileRequestToJson(
  _CreateSynastryProfileRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'birthDate': instance.birthDate,
  'birthTime': instance.birthTime,
  'birthCity': instance.birthCity,
  'timezone': instance.timezone,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'gender': _$SynastryProfileGenderEnumMap[instance.gender]!,
  'sexualOrientation':
      ?_$SynastryProfileOrientationEnumMap[instance.sexualOrientation],
};

const _$SynastryProfileGenderEnumMap = {
  SynastryProfileGender.male: 'male',
  SynastryProfileGender.female: 'female',
  SynastryProfileGender.other: 'other',
};

const _$SynastryProfileOrientationEnumMap = {
  SynastryProfileOrientation.gay: 'gay',
  SynastryProfileOrientation.lesbian: 'lesbian',
  SynastryProfileOrientation.bisexual: 'bisexual',
  SynastryProfileOrientation.pansexual: 'pansexual',
  SynastryProfileOrientation.asexual: 'asexual',
  SynastryProfileOrientation.other: 'other',
};
