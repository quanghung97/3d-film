// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transit_news_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransitNewsResponse _$TransitNewsResponseFromJson(Map<String, dynamic> json) =>
    _TransitNewsResponse(
      asOf: json['asOf'] as String,
      empty: json['empty'] as bool,
      events:
          (json['events'] as List<dynamic>?)
              ?.map(
                (e) => TransitEventResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <TransitEventResponse>[],
      aspects:
          (json['aspects'] as List<dynamic>?)
              ?.map(
                (e) =>
                    TransitAspectResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <TransitAspectResponse>[],
    );

Map<String, dynamic> _$TransitNewsResponseToJson(
  _TransitNewsResponse instance,
) => <String, dynamic>{
  'asOf': instance.asOf,
  'empty': instance.empty,
  'events': instance.events,
  'aspects': instance.aspects,
};

_TransitEventResponse _$TransitEventResponseFromJson(
  Map<String, dynamic> json,
) => _TransitEventResponse(
  id: json['id'] as String,
  planet: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['planet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  eventType: json['eventType'] as String,
  sign: $enumDecode(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  nakshatra: json['nakshatra'] as String,
  occursAtUtc: json['occursAtUtc'] as String,
);

Map<String, dynamic> _$TransitEventResponseToJson(
  _TransitEventResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'planet': _$AstrologyPlanetEnumMap[instance.planet]!,
  'eventType': instance.eventType,
  'sign': _$ZodiacSignEnumMap[instance.sign]!,
  'nakshatra': instance.nakshatra,
  'occursAtUtc': instance.occursAtUtc,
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
  ZodiacSign.unknown: 'unknown',
};

_TransitAspectResponse _$TransitAspectResponseFromJson(
  Map<String, dynamic> json,
) => _TransitAspectResponse(
  pairKey: json['pairKey'] as String,
  aspectingPlanet: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['aspectingPlanet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  aspectedPlanet: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['aspectedPlanet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  aspectingSign: $enumDecode(
    _$ZodiacSignEnumMap,
    json['aspectingSign'],
    unknownValue: ZodiacSign.unknown,
  ),
  aspectedSign: $enumDecode(
    _$ZodiacSignEnumMap,
    json['aspectedSign'],
    unknownValue: ZodiacSign.unknown,
  ),
  aspectHouse: (json['aspectHouse'] as num).toInt(),
  westernEquivalentAspectType:
      $enumDecodeNullable(
        _$WesternEquivalentAspectTypeEnumMap,
        json['westernEquivalentAspectType'],
        unknownValue: WesternEquivalentAspectType.unknown,
      ) ??
      WesternEquivalentAspectType.unknown,
  aspectingRetrograde: json['aspectingRetrograde'] as bool,
  aspectedRetrograde: json['aspectedRetrograde'] as bool,
  entryAtUtc: json['entryAtUtc'] as String,
  exactAtUtc: json['exactAtUtc'] as String,
  exitAtUtc: json['exitAtUtc'] as String,
);

Map<String, dynamic> _$TransitAspectResponseToJson(
  _TransitAspectResponse instance,
) => <String, dynamic>{
  'pairKey': instance.pairKey,
  'aspectingPlanet': _$AstrologyPlanetEnumMap[instance.aspectingPlanet]!,
  'aspectedPlanet': _$AstrologyPlanetEnumMap[instance.aspectedPlanet]!,
  'aspectingSign': _$ZodiacSignEnumMap[instance.aspectingSign]!,
  'aspectedSign': _$ZodiacSignEnumMap[instance.aspectedSign]!,
  'aspectHouse': instance.aspectHouse,
  'westernEquivalentAspectType':
      _$WesternEquivalentAspectTypeEnumMap[instance
          .westernEquivalentAspectType]!,
  'aspectingRetrograde': instance.aspectingRetrograde,
  'aspectedRetrograde': instance.aspectedRetrograde,
  'entryAtUtc': instance.entryAtUtc,
  'exactAtUtc': instance.exactAtUtc,
  'exitAtUtc': instance.exitAtUtc,
};

const _$WesternEquivalentAspectTypeEnumMap = {
  WesternEquivalentAspectType.conjunction: 'CONJUNCTION',
  WesternEquivalentAspectType.sextile: 'SEXTILE',
  WesternEquivalentAspectType.square: 'SQUARE',
  WesternEquivalentAspectType.trine: 'TRINE',
  WesternEquivalentAspectType.opposition: 'OPPOSITION',
  WesternEquivalentAspectType.quincunx: 'QUINCUNX',
  WesternEquivalentAspectType.unknown: 'UNKNOWN',
};
