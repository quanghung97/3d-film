// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_transit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationTransitResponse _$ConversationTransitResponseFromJson(
  Map<String, dynamic> json,
) => _ConversationTransitResponse(
  eventId: json['eventId'] as String,
  title: json['title'] as String,
  planet: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['planet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  occursAt: DateTime.parse(json['occursAt'] as String),
  description: json['description'] as String?,
);

Map<String, dynamic> _$ConversationTransitResponseToJson(
  _ConversationTransitResponse instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'title': instance.title,
  'planet': _$AstrologyPlanetEnumMap[instance.planet]!,
  'occursAt': instance.occursAt.toIso8601String(),
  'description': instance.description,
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
