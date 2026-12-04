// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'film_upcoming_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilmUpcomingResponse _$FilmUpcomingResponseFromJson(
  Map<String, dynamic> json,
) => FilmUpcomingResponse(
  asOf: DateTime.parse(json['asOf'] as String),
  sky: json['sky'] as Map<String, dynamic>,
  cards: (json['cards'] as List<dynamic>)
      .map((e) => FilmUpcomingCardResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

FilmUpcomingCardResponse _$FilmUpcomingCardResponseFromJson(
  Map<String, dynamic> json,
) => FilmUpcomingCardResponse(
  id: json['id'] as String,
  masterTitle: json['masterTitle'] as String,
  sortAtUtc: DateTime.parse(json['sortAtUtc'] as String),
  topics: (json['topics'] as List<dynamic>)
      .map(
        (e) => UpcomingTransitTopicResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  scene: json['scene'] == null
      ? null
      : FilmUpcomingSceneResponse.fromJson(
          json['scene'] as Map<String, dynamic>,
        ),
);

FilmUpcomingSceneResponse _$FilmUpcomingSceneResponseFromJson(
  Map<String, dynamic> json,
) => FilmUpcomingSceneResponse(
  bodyIds: (json['bodyIds'] as List<dynamic>)
      .map(
        (e) => $enumDecode(
          _$AstrologyPlanetEnumMap,
          e,
          unknownValue: AstrologyPlanet.unknown,
        ),
      )
      .toList(),
  eventAtUtc: json['eventAtUtc'] == null
      ? null
      : DateTime.parse(json['eventAtUtc'] as String),
  entryAtUtc: json['entryAtUtc'] == null
      ? null
      : DateTime.parse(json['entryAtUtc'] as String),
  exactAtUtc: json['exactAtUtc'] == null
      ? null
      : DateTime.parse(json['exactAtUtc'] as String),
  exitAtUtc: json['exitAtUtc'] == null
      ? null
      : DateTime.parse(json['exitAtUtc'] as String),
  aspect: json['aspect'] == null
      ? null
      : FilmUpcomingAspectResponse.fromJson(
          json['aspect'] as Map<String, dynamic>,
        ),
);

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

FilmUpcomingAspectResponse _$FilmUpcomingAspectResponseFromJson(
  Map<String, dynamic> json,
) => FilmUpcomingAspectResponse(
  actorBodyId: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['actorBodyId'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  targetBodyId: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['targetBodyId'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  aspectHouse: (json['aspectHouse'] as num).toInt(),
  aspectType: json['aspectType'] as String,
  targetAngleDeg: (json['targetAngleDeg'] as num).toDouble(),
);
