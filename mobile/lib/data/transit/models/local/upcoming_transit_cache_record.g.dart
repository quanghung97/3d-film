// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upcoming_transit_cache_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpcomingTransitCacheRecord _$UpcomingTransitCacheRecordFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitCacheRecord(
  version: (json['version'] as num).toInt(),
  transits: (json['transits'] as List<dynamic>)
      .map((e) => CachedUpcomingTransit.fromJson(e as Map<String, dynamic>))
      .toList(),
  fetchedAt: DateTime.parse(json['fetchedAt'] as String),
  contextKey: json['contextKey'] as String,
);

Map<String, dynamic> _$UpcomingTransitCacheRecordToJson(
  _UpcomingTransitCacheRecord instance,
) => <String, dynamic>{
  'version': instance.version,
  'transits': instance.transits,
  'fetchedAt': instance.fetchedAt.toIso8601String(),
  'contextKey': instance.contextKey,
};

_CachedUpcomingTransitTopic _$CachedUpcomingTransitTopicFromJson(
  Map<String, dynamic> json,
) => _CachedUpcomingTransitTopic(
  topicId: json['topicId'] as String,
  label: json['label'] as String,
  title: json['title'] as String,
  narrative: json['narrative'] as String,
  chatQuestion: json['chatQuestion'] as String,
);

Map<String, dynamic> _$CachedUpcomingTransitTopicToJson(
  _CachedUpcomingTransitTopic instance,
) => <String, dynamic>{
  'topicId': instance.topicId,
  'label': instance.label,
  'title': instance.title,
  'narrative': instance.narrative,
  'chatQuestion': instance.chatQuestion,
};

_CachedUpcomingTransit _$CachedUpcomingTransitFromJson(
  Map<String, dynamic> json,
) => _CachedUpcomingTransit(
  id: json['id'] as String,
  planet: $enumDecode(_$AstrologyPlanetEnumMap, json['planet']),
  type: $enumDecode(_$TransitEventTypeEnumMap, json['type']),
  sign: $enumDecode(_$ZodiacSignEnumMap, json['sign']),
  nakshatra: json['nakshatra'] as String,
  occursAt: DateTime.parse(json['occursAt'] as String),
  narrativeWindow: json['narrativeWindow'] == null
      ? null
      : TransitNarrativeWindowResponse.fromJson(
          json['narrativeWindow'] as Map<String, dynamic>,
        ),
  timing:
      $enumDecodeNullable(
        _$UpcomingTransitTimingEnumMap,
        json['timing'],
        unknownValue: UpcomingTransitTiming.unknown,
      ) ??
      UpcomingTransitTiming.future,
  title: json['title'] as String?,
  description: json['description'] as String?,
  astroNote: json['astroNote'] as String?,
  masterTitle: json['masterTitle'] as String?,
  house: (json['house'] as num?)?.toInt(),
  topics:
      (json['topics'] as List<dynamic>?)
          ?.map(
            (e) =>
                CachedUpcomingTransitTopic.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <CachedUpcomingTransitTopic>[],
  why: json['why'] == null
      ? null
      : UpcomingTransitWhyResponse.fromJson(
          json['why'] as Map<String, dynamic>,
        ),
  chatQuestions:
      (json['chatQuestions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  entryAt: json['entryAt'] == null
      ? null
      : DateTime.parse(json['entryAt'] as String),
  exactAt: json['exactAt'] == null
      ? null
      : DateTime.parse(json['exactAt'] as String),
  exitAt: json['exitAt'] == null
      ? null
      : DateTime.parse(json['exitAt'] as String),
);

Map<String, dynamic> _$CachedUpcomingTransitToJson(
  _CachedUpcomingTransit instance,
) => <String, dynamic>{
  'id': instance.id,
  'planet': _$AstrologyPlanetEnumMap[instance.planet]!,
  'type': _$TransitEventTypeEnumMap[instance.type]!,
  'sign': _$ZodiacSignEnumMap[instance.sign]!,
  'nakshatra': instance.nakshatra,
  'occursAt': instance.occursAt.toIso8601String(),
  'narrativeWindow': instance.narrativeWindow,
  'timing': _$UpcomingTransitTimingEnumMap[instance.timing]!,
  'title': instance.title,
  'description': instance.description,
  'astroNote': instance.astroNote,
  'masterTitle': instance.masterTitle,
  'house': instance.house,
  'topics': instance.topics,
  'why': instance.why,
  'chatQuestions': instance.chatQuestions,
  'entryAt': instance.entryAt?.toIso8601String(),
  'exactAt': instance.exactAt?.toIso8601String(),
  'exitAt': instance.exitAt?.toIso8601String(),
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

const _$TransitEventTypeEnumMap = {
  TransitEventType.signChange: 'Sign_Change',
  TransitEventType.nakshatraChange: 'Nakshatra_Change',
  TransitEventType.lunarMansionChange: 'Lunar_Mansion_Change',
  TransitEventType.padaChange: 'Pada_Change',
  TransitEventType.quarterChange: 'Quarter_Change',
  TransitEventType.retrograde: 'Retrograde',
  TransitEventType.direct: 'Direct',
  TransitEventType.unknown: 'unknown',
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

const _$UpcomingTransitTimingEnumMap = {
  UpcomingTransitTiming.justHappened: 'just_happened',
  UpcomingTransitTiming.ongoing: 'ongoing',
  UpcomingTransitTiming.future: 'future',
  UpcomingTransitTiming.unknown: 'unknown',
};
