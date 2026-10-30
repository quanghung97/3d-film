// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pratyantardasha_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PratyantardashaRequest _$PratyantardashaRequestFromJson(
  Map<String, dynamic> json,
) => _PratyantardashaRequest(
  antarPlanet: $enumDecode(_$AstrologyPlanetEnumMap, json['antarPlanet']),
  antarStartDate: json['antarStartDate'] as String,
  antarEndDate: json['antarEndDate'] as String,
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  language: json['language'] as String,
);

Map<String, dynamic> _$PratyantardashaRequestToJson(
  _PratyantardashaRequest instance,
) => <String, dynamic>{
  'antarPlanet': _$AstrologyPlanetEnumMap[instance.antarPlanet]!,
  'antarStartDate': instance.antarStartDate,
  'antarEndDate': instance.antarEndDate,
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'language': instance.language,
};

const _$AstrologyPlanetEnumMap = {
  AstrologyPlanet.sun: 'Sun',
  AstrologyPlanet.moon: 'Moon',
  AstrologyPlanet.mercury: 'Mercury',
  AstrologyPlanet.venus: 'Venus',
  AstrologyPlanet.mars: 'Mars',
  AstrologyPlanet.jupiter: 'Jupiter',
  AstrologyPlanet.saturn: 'Saturn',
  AstrologyPlanet.rahu: 'Rahu',
  AstrologyPlanet.ketu: 'Ketu',
  AstrologyPlanet.uranus: 'Uranus',
  AstrologyPlanet.neptune: 'Neptune',
  AstrologyPlanet.pluto: 'Pluto',
  AstrologyPlanet.unknown: 'unknown',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
