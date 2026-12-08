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
  timing: $enumDecodeNullable(
    _$UpcomingTransitTimingEnumMap,
    json['timing'],
    unknownValue: UpcomingTransitTiming.unknown,
  ),
  milestones: json['milestones'] == null
      ? null
      : UpcomingTransitMilestonesResponse.fromJson(
          json['milestones'] as Map<String, dynamic>,
        ),
  eventType: $enumDecodeNullable(
    _$FilmUpcomingEventTypeEnumMap,
    json['eventType'],
    unknownValue: FilmUpcomingEventType.unknown,
  ),
  house: (json['house'] as num?)?.toInt(),
  scene: json['scene'] == null
      ? null
      : FilmUpcomingSceneResponse.fromJson(
          json['scene'] as Map<String, dynamic>,
        ),
);

const _$UpcomingTransitTimingEnumMap = {
  UpcomingTransitTiming.justHappened: 'just_happened',
  UpcomingTransitTiming.ongoing: 'ongoing',
  UpcomingTransitTiming.future: 'future',
  UpcomingTransitTiming.unknown: 'unknown',
};

const _$FilmUpcomingEventTypeEnumMap = {
  FilmUpcomingEventType.ingress: 'Ingress',
  FilmUpcomingEventType.stationRetrograde: 'Station Retrograde',
  FilmUpcomingEventType.stationDirect: 'Station Direct',
  FilmUpcomingEventType.combustEntry: 'Combust_Entry',
  FilmUpcomingEventType.combustExit: 'Combust_Exit',
  FilmUpcomingEventType.newMoon: 'New_Moon',
  FilmUpcomingEventType.fullMoon: 'Full_Moon',
  FilmUpcomingEventType.solarEclipse: 'Solar_Eclipse',
  FilmUpcomingEventType.lunarEclipse: 'Lunar_Eclipse',
  FilmUpcomingEventType.aspect: 'aspect',
  FilmUpcomingEventType.unknown: 'unknown',
};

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
  fromSign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['fromSign'],
    unknownValue: ZodiacSign.unknown,
  ),
  toSign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['toSign'],
    unknownValue: ZodiacSign.unknown,
  ),
  eclipseSubtype: $enumDecodeNullable(
    _$FilmEclipseSubtypeEnumMap,
    json['eclipseSubtype'],
    unknownValue: FilmEclipseSubtype.unknown,
  ),
  combustDirectOrbDeg: (json['combustDirectOrbDeg'] as num?)?.toDouble(),
  combustRetrogradeOrbDeg: (json['combustRetrogradeOrbDeg'] as num?)
      ?.toDouble(),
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

const _$ZodiacSignEnumMap = {
  ZodiacSign.aries: 'Aries',
  ZodiacSign.taurus: 'Taurus',
  ZodiacSign.gemini: 'Gemini',
  ZodiacSign.cancer: 'Cancer',
  ZodiacSign.leo: 'Leo',
  ZodiacSign.virgo: 'Virgo',
  ZodiacSign.libra: 'Libra',
  ZodiacSign.scorpio: 'Scorpio',
  ZodiacSign.sagittarius: 'Sagittarius',
  ZodiacSign.capricorn: 'Capricorn',
  ZodiacSign.aquarius: 'Aquarius',
  ZodiacSign.pisces: 'Pisces',
  ZodiacSign.purvaBhadrapadaNakshatra: 'Purva Bhadrapada Nakshatra',
  ZodiacSign.unknown: 'unknown',
};

const _$FilmEclipseSubtypeEnumMap = {
  FilmEclipseSubtype.total: 'Total',
  FilmEclipseSubtype.partial: 'Partial',
  FilmEclipseSubtype.annular: 'Annular',
  FilmEclipseSubtype.hybrid: 'Hybrid',
  FilmEclipseSubtype.unknown: 'unknown',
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
