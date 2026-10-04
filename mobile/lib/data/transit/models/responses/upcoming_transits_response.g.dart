// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upcoming_transits_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpcomingTransitsResponse _$UpcomingTransitsResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitsResponse(
  cards:
      (json['cards'] as List<dynamic>?)
          ?.map(
            (e) =>
                UpcomingTransitCardResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <UpcomingTransitCardResponse>[],
);

Map<String, dynamic> _$UpcomingTransitsResponseToJson(
  _UpcomingTransitsResponse instance,
) => <String, dynamic>{'cards': instance.cards};

_UpcomingTransitCardResponse _$UpcomingTransitCardResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitCardResponse(
  id: json['id'] as String,
  planet: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['planet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  eventType: $enumDecode(
    _$TransitEventTypeEnumMap,
    json['eventType'],
    unknownValue: TransitEventType.unknown,
  ),
  sign: $enumDecode(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  title: json['title'] as String,
  narrative: json['narrative'] as String,
  astroNote: json['astroNote'] as String,
  chatQuestion: json['chatQuestion'] as String,
  sortAtUtc: json['sortAtUtc'] as String,
  milestones: UpcomingTransitMilestonesResponse.fromJson(
    json['milestones'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$UpcomingTransitCardResponseToJson(
  _UpcomingTransitCardResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'planet': _$AstrologyPlanetEnumMap[instance.planet]!,
  'eventType': _$TransitEventTypeEnumMap[instance.eventType]!,
  'sign': _$ZodiacSignEnumMap[instance.sign]!,
  'title': instance.title,
  'narrative': instance.narrative,
  'astroNote': instance.astroNote,
  'chatQuestion': instance.chatQuestion,
  'sortAtUtc': instance.sortAtUtc,
  'milestones': instance.milestones,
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

_UpcomingTransitMilestonesResponse _$UpcomingTransitMilestonesResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitMilestonesResponse(
  entryAtUtc: json['entryAtUtc'] as String?,
  exitAtUtc: json['exitAtUtc'] as String?,
);

Map<String, dynamic> _$UpcomingTransitMilestonesResponseToJson(
  _UpcomingTransitMilestonesResponse instance,
) => <String, dynamic>{
  'entryAtUtc': instance.entryAtUtc,
  'exitAtUtc': instance.exitAtUtc,
};
