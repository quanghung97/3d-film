// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pratyantardasha_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PratyantardashaResponse _$PratyantardashaResponseFromJson(
  Map<String, dynamic> json,
) => _PratyantardashaResponse(
  pratyantardasas: (json['pratyantardasas'] as List<dynamic>)
      .map((e) => PratyantardashaItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PratyantardashaResponseToJson(
  _PratyantardashaResponse instance,
) => <String, dynamic>{'pratyantardasas': instance.pratyantardasas};

_PratyantardashaItem _$PratyantardashaItemFromJson(Map<String, dynamic> json) =>
    _PratyantardashaItem(
      planet: $enumDecode(_$AstrologyPlanetEnumMap, json['planet']),
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String,
      meaning: (json['meaning'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
    );

Map<String, dynamic> _$PratyantardashaItemToJson(
  _PratyantardashaItem instance,
) => <String, dynamic>{
  'planet': _$AstrologyPlanetEnumMap[instance.planet]!,
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'meaning': instance.meaning,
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
