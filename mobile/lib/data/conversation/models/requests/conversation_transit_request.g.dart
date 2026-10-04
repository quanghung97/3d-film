// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_transit_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationTransitRequest _$ConversationTransitRequestFromJson(
  Map<String, dynamic> json,
) => _ConversationTransitRequest(
  eventId: json['eventId'] as String,
  title: json['title'] as String,
  planet: $enumDecode(_$AstrologyPlanetEnumMap, json['planet']),
  occursAt: DateTime.parse(json['occursAt'] as String),
  description: json['description'] as String?,
  astroNote: json['astroNote'] as String?,
  entryAt: json['entryAt'] == null
      ? null
      : DateTime.parse(json['entryAt'] as String),
  exitAt: json['exitAt'] == null
      ? null
      : DateTime.parse(json['exitAt'] as String),
);

Map<String, dynamic> _$ConversationTransitRequestToJson(
  _ConversationTransitRequest instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'title': instance.title,
  'planet': _$AstrologyPlanetEnumMap[instance.planet]!,
  'occursAt': instance.occursAt.toIso8601String(),
  'description': ?instance.description,
  'astroNote': ?instance.astroNote,
  'entryAt': ?instance.entryAt?.toIso8601String(),
  'exitAt': ?instance.exitAt?.toIso8601String(),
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
