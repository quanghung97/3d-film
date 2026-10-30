// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upcoming_transit_why_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpcomingTransitWhyResponse _$UpcomingTransitWhyResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitWhyResponse(
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  transit:
      (json['transit'] as List<dynamic>?)
          ?.map(
            (e) =>
                UpcomingTransitFactResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <UpcomingTransitFactResponse>[],
  dashaPeriods:
      (json['dashaPeriods'] as List<dynamic>?)
          ?.map(
            (e) => UpcomingTransitDashaPeriodResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const <UpcomingTransitDashaPeriodResponse>[],
  matches:
      (json['matches'] as List<dynamic>?)
          ?.map(
            (e) => UpcomingTransitMatchResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const <UpcomingTransitMatchResponse>[],
  primaryMatch: json['primaryMatch'] == null
      ? null
      : UpcomingTransitMatchResponse.fromJson(
          json['primaryMatch'] as Map<String, dynamic>,
        ),
  houseThemes:
      (json['houseThemes'] as List<dynamic>?)
          ?.map(
            (e) => UpcomingTransitHouseThemeResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const <UpcomingTransitHouseThemeResponse>[],
);

Map<String, dynamic> _$UpcomingTransitWhyResponseToJson(
  _UpcomingTransitWhyResponse instance,
) => <String, dynamic>{
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'transit': instance.transit,
  'dashaPeriods': instance.dashaPeriods,
  'matches': instance.matches,
  'primaryMatch': instance.primaryMatch,
  'houseThemes': instance.houseThemes,
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};

_UpcomingTransitFactResponse _$UpcomingTransitFactResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitFactResponse(
  planet: const UpcomingTransitPlanetConverter().fromJson(
    json['planet'] as String,
  ),
  sign: $enumDecode(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  house: (json['house'] as num).toInt(),
  source: json['source'] as String,
);

Map<String, dynamic> _$UpcomingTransitFactResponseToJson(
  _UpcomingTransitFactResponse instance,
) => <String, dynamic>{
  'planet': const UpcomingTransitPlanetConverter().toJson(instance.planet),
  'sign': _$ZodiacSignEnumMap[instance.sign]!,
  'house': instance.house,
  'source': instance.source,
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

_UpcomingTransitDashaPeriodResponse
_$UpcomingTransitDashaPeriodResponseFromJson(Map<String, dynamic> json) =>
    _UpcomingTransitDashaPeriodResponse(
      tier: $enumDecode(
        _$TransitDashaTierEnumMap,
        json['tier'],
        unknownValue: TransitDashaTier.unknown,
      ),
      lord: const UpcomingTransitPlanetConverter().fromJson(
        json['lord'] as String,
      ),
      governedHouses:
          (json['governedHouses'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      occupiedHouse: (json['occupiedHouse'] as num?)?.toInt(),
      activatedHouses:
          (json['activatedHouses'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
    );

Map<String, dynamic> _$UpcomingTransitDashaPeriodResponseToJson(
  _UpcomingTransitDashaPeriodResponse instance,
) => <String, dynamic>{
  'tier': _$TransitDashaTierEnumMap[instance.tier]!,
  'lord': const UpcomingTransitPlanetConverter().toJson(instance.lord),
  'governedHouses': instance.governedHouses,
  'occupiedHouse': instance.occupiedHouse,
  'activatedHouses': instance.activatedHouses,
};

const _$TransitDashaTierEnumMap = {
  TransitDashaTier.maha: 'maha',
  TransitDashaTier.antar: 'antar',
  TransitDashaTier.praty: 'praty',
  TransitDashaTier.unknown: 'unknown',
};

_UpcomingTransitMatchResponse _$UpcomingTransitMatchResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitMatchResponse(
  tier: $enumDecode(
    _$TransitDashaTierEnumMap,
    json['tier'],
    unknownValue: TransitDashaTier.unknown,
  ),
  lord: const UpcomingTransitPlanetConverter().fromJson(json['lord'] as String),
  relation: $enumDecode(
    _$TransitMatchRelationEnumMap,
    json['relation'],
    unknownValue: TransitMatchRelation.unknown,
  ),
  planet: const UpcomingTransitPlanetConverter().fromJson(
    json['planet'] as String,
  ),
  sign: $enumDecode(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  house: (json['house'] as num).toInt(),
  governedHouses:
      (json['governedHouses'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  occupiedHouse: (json['occupiedHouse'] as num?)?.toInt(),
);

Map<String, dynamic> _$UpcomingTransitMatchResponseToJson(
  _UpcomingTransitMatchResponse instance,
) => <String, dynamic>{
  'tier': _$TransitDashaTierEnumMap[instance.tier]!,
  'lord': const UpcomingTransitPlanetConverter().toJson(instance.lord),
  'relation': _$TransitMatchRelationEnumMap[instance.relation]!,
  'planet': const UpcomingTransitPlanetConverter().toJson(instance.planet),
  'sign': _$ZodiacSignEnumMap[instance.sign]!,
  'house': instance.house,
  'governedHouses': instance.governedHouses,
  'occupiedHouse': instance.occupiedHouse,
};

const _$TransitMatchRelationEnumMap = {
  TransitMatchRelation.direct: 'direct',
  TransitMatchRelation.indirect: 'indirect',
  TransitMatchRelation.unknown: 'unknown',
};

_UpcomingTransitHouseThemeResponse _$UpcomingTransitHouseThemeResponseFromJson(
  Map<String, dynamic> json,
) => _UpcomingTransitHouseThemeResponse(
  house: (json['house'] as num).toInt(),
  theme: json['theme'] as String,
);

Map<String, dynamic> _$UpcomingTransitHouseThemeResponseToJson(
  _UpcomingTransitHouseThemeResponse instance,
) => <String, dynamic>{'house': instance.house, 'theme': instance.theme};
