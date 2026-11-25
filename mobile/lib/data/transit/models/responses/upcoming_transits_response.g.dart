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
  eventType: $enumDecode(
    _$TransitEventTypeEnumMap,
    json['eventType'],
    unknownValue: TransitEventType.unknown,
  ),
  title: json['title'] as String,
  narrative: json['narrative'] as String,
  astroNote: json['astroNote'] as String,
  sortAtUtc: json['sortAtUtc'] as String,
  milestones: UpcomingTransitMilestonesResponse.fromJson(
    json['milestones'] as Map<String, dynamic>,
  ),
  masterTitle: json['masterTitle'] as String?,
  house: (json['house'] as num?)?.toInt(),
  topics:
      (json['topics'] as List<dynamic>?)
          ?.map(
            (e) => UpcomingTransitTopicResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const <UpcomingTransitTopicResponse>[],
  timing:
      $enumDecodeNullable(
        _$UpcomingTransitTimingEnumMap,
        json['timing'],
        unknownValue: UpcomingTransitTiming.unknown,
      ) ??
      UpcomingTransitTiming.future,
  chatQuestions:
      (json['chatQuestions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  planet: json['planet'] == null
      ? AstrologyPlanet.unknown
      : const UpcomingTransitPlanetConverter().fromJson(
          json['planet'] as String,
        ),
  sign:
      $enumDecodeNullable(
        _$ZodiacSignEnumMap,
        json['sign'],
        unknownValue: ZodiacSign.unknown,
      ) ??
      ZodiacSign.unknown,
  why: json['why'] == null
      ? null
      : UpcomingTransitWhyResponse.fromJson(
          json['why'] as Map<String, dynamic>,
        ),
  narrativeWindow: json['narrativeWindow'] == null
      ? null
      : TransitNarrativeWindowResponse.fromJson(
          json['narrativeWindow'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$UpcomingTransitCardResponseToJson(
  _UpcomingTransitCardResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'eventType': _$TransitEventTypeEnumMap[instance.eventType]!,
  'title': instance.title,
  'narrative': instance.narrative,
  'astroNote': instance.astroNote,
  'sortAtUtc': instance.sortAtUtc,
  'milestones': instance.milestones,
  'masterTitle': instance.masterTitle,
  'house': instance.house,
  'topics': instance.topics,
  'timing': _$UpcomingTransitTimingEnumMap[instance.timing]!,
  'chatQuestions': instance.chatQuestions,
  'planet': const UpcomingTransitPlanetConverter().toJson(instance.planet),
  'sign': _$ZodiacSignEnumMap[instance.sign]!,
  'why': instance.why,
  'narrativeWindow': instance.narrativeWindow,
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

const _$UpcomingTransitTimingEnumMap = {
  UpcomingTransitTiming.justHappened: 'just_happened',
  UpcomingTransitTiming.ongoing: 'ongoing',
  UpcomingTransitTiming.future: 'future',
  UpcomingTransitTiming.unknown: 'unknown',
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

_UpcomingTransitTopicResponse _$UpcomingTransitTopicResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitTopicResponse(
  topicId: json['topicId'] as String,
  label: json['label'] as String,
  title: json['title'] as String,
  narrative: json['narrative'] as String,
  chatQuestion: json['chatQuestion'] as String,
);

Map<String, dynamic> _$UpcomingTransitTopicResponseToJson(
  _UpcomingTransitTopicResponse instance,
) => <String, dynamic>{
  'topicId': instance.topicId,
  'label': instance.label,
  'title': instance.title,
  'narrative': instance.narrative,
  'chatQuestion': instance.chatQuestion,
};

_UpcomingTransitMilestonesResponse _$UpcomingTransitMilestonesResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitMilestonesResponse(
  entryAtUtc: json['entryAtUtc'] as String?,
  exactAtUtc: json['exactAtUtc'] as String?,
  exitAtUtc: json['exitAtUtc'] as String?,
);

Map<String, dynamic> _$UpcomingTransitMilestonesResponseToJson(
  _UpcomingTransitMilestonesResponse instance,
) => <String, dynamic>{
  'entryAtUtc': instance.entryAtUtc,
  'exactAtUtc': instance.exactAtUtc,
  'exitAtUtc': instance.exitAtUtc,
};
