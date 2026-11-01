// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'synastry_result_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SynastryKootaScoreResponse _$SynastryKootaScoreResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryKootaScoreResponse(
  vedicFactor: $enumDecode(
    _$KootaFactorEnumEnumMap,
    _readKootaFactor(json, 'vedicFactor'),
    unknownValue: KootaFactorEnum.unknown,
  ),
  score: json['score'] as num,
  maxScore: json['maxScore'] as num,
  detail: json['detail'] as String,
  detailLabel: json['detailLabel'] as String?,
);

Map<String, dynamic> _$SynastryKootaScoreResponseToJson(
  _SynastryKootaScoreResponse instance,
) => <String, dynamic>{
  'vedicFactor': _$KootaFactorEnumEnumMap[instance.vedicFactor]!,
  'score': instance.score,
  'maxScore': instance.maxScore,
  'detail': instance.detail,
  'detailLabel': instance.detailLabel,
};

const _$KootaFactorEnumEnumMap = {
  KootaFactorEnum.varna: 'Varna',
  KootaFactorEnum.vashya: 'Vashya',
  KootaFactorEnum.tara: 'Tara',
  KootaFactorEnum.yoni: 'Yoni',
  KootaFactorEnum.grahaMaitri: 'Graha Maitri',
  KootaFactorEnum.gana: 'Gana',
  KootaFactorEnum.bhakoot: 'Bhakoot',
  KootaFactorEnum.nadi: 'Nadi',
  KootaFactorEnum.unknown: 'unknown',
};

_SynastryAshtaKootaResponse _$SynastryAshtaKootaResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryAshtaKootaResponse(
  scores: (json['scores'] as List<dynamic>)
      .map(
        (e) => SynastryKootaScoreResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  total: json['total'] as num,
  maxTotal: json['maxTotal'] as num,
);

Map<String, dynamic> _$SynastryAshtaKootaResponseToJson(
  _SynastryAshtaKootaResponse instance,
) => <String, dynamic>{
  'scores': instance.scores,
  'total': instance.total,
  'maxTotal': instance.maxTotal,
};

_SynastryLagnaComparisonResponse _$SynastryLagnaComparisonResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryLagnaComparisonResponse(
  signA: $enumDecode(
    _$ZodiacSignEnumMap,
    json['signA'],
    unknownValue: ZodiacSign.unknown,
  ),
  signB: $enumDecode(
    _$ZodiacSignEnumMap,
    json['signB'],
    unknownValue: ZodiacSign.unknown,
  ),
  sameSign: json['sameSign'] as bool,
  lordRelationship: $enumDecode(
    _$SynastryLordRelationshipEnumMap,
    json['lordRelationship'],
  ),
);

Map<String, dynamic> _$SynastryLagnaComparisonResponseToJson(
  _SynastryLagnaComparisonResponse instance,
) => <String, dynamic>{
  'signA': _$ZodiacSignEnumMap[instance.signA]!,
  'signB': _$ZodiacSignEnumMap[instance.signB]!,
  'sameSign': instance.sameSign,
  'lordRelationship':
      _$SynastryLordRelationshipEnumMap[instance.lordRelationship]!,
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

const _$SynastryLordRelationshipEnumMap = {
  SynastryLordRelationship.same: 'same',
  SynastryLordRelationship.friend: 'friend',
  SynastryLordRelationship.enemy: 'enemy',
  SynastryLordRelationship.neutral: 'neutral',
};

_SynastryHouseOverlayResponse _$SynastryHouseOverlayResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryHouseOverlayResponse(
  planet: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['planet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  ownerLabel: $enumDecode(_$SynastryPartnerLabelEnumMap, json['ownerLabel']),
  houseInPartnerChart: (json['houseInPartnerChart'] as num).toInt(),
);

Map<String, dynamic> _$SynastryHouseOverlayResponseToJson(
  _SynastryHouseOverlayResponse instance,
) => <String, dynamic>{
  'planet': _$AstrologyPlanetEnumMap[instance.planet]!,
  'ownerLabel': _$SynastryPartnerLabelEnumMap[instance.ownerLabel]!,
  'houseInPartnerChart': instance.houseInPartnerChart,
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

const _$SynastryPartnerLabelEnumMap = {
  SynastryPartnerLabel.a: 'A',
  SynastryPartnerLabel.b: 'B',
};

_SynastryCrossAspectResponse _$SynastryCrossAspectResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryCrossAspectResponse(
  fromPlanet: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['fromPlanet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  fromOwner: $enumDecode(_$SynastryPartnerLabelEnumMap, json['fromOwner']),
  toHouseInOtherChart: (json['toHouseInOtherChart'] as num).toInt(),
  toOwner: $enumDecode(_$SynastryPartnerLabelEnumMap, json['toOwner']),
  houseCount: (json['houseCount'] as num).toInt(),
  strength: json['strength'] as String,
);

Map<String, dynamic> _$SynastryCrossAspectResponseToJson(
  _SynastryCrossAspectResponse instance,
) => <String, dynamic>{
  'fromPlanet': _$AstrologyPlanetEnumMap[instance.fromPlanet]!,
  'fromOwner': _$SynastryPartnerLabelEnumMap[instance.fromOwner]!,
  'toHouseInOtherChart': instance.toHouseInOtherChart,
  'toOwner': _$SynastryPartnerLabelEnumMap[instance.toOwner]!,
  'houseCount': instance.houseCount,
  'strength': instance.strength,
};

_SynastryTightConjunctionResponse _$SynastryTightConjunctionResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryTightConjunctionResponse(
  planetA: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['planetA'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  planetB: $enumDecode(
    _$AstrologyPlanetEnumMap,
    json['planetB'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  sign: $enumDecode(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  orbDegrees: (json['orbDegrees'] as num).toDouble(),
);

Map<String, dynamic> _$SynastryTightConjunctionResponseToJson(
  _SynastryTightConjunctionResponse instance,
) => <String, dynamic>{
  'planetA': _$AstrologyPlanetEnumMap[instance.planetA]!,
  'planetB': _$AstrologyPlanetEnumMap[instance.planetB]!,
  'sign': _$ZodiacSignEnumMap[instance.sign]!,
  'orbDegrees': instance.orbDegrees,
};

_SynastryFactsResponse _$SynastryFactsResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryFactsResponse(
  houseOverlay: (json['houseOverlay'] as List<dynamic>)
      .map(
        (e) => SynastryHouseOverlayResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  crossAspects: (json['crossAspects'] as List<dynamic>)
      .map(
        (e) => SynastryCrossAspectResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  tightConjunctions: (json['tightConjunctions'] as List<dynamic>)
      .map(
        (e) => SynastryTightConjunctionResponse.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
  lagnaComparison: json['lagnaComparison'] == null
      ? null
      : SynastryLagnaComparisonResponse.fromJson(
          json['lagnaComparison'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$SynastryFactsResponseToJson(
  _SynastryFactsResponse instance,
) => <String, dynamic>{
  'houseOverlay': instance.houseOverlay,
  'crossAspects': instance.crossAspects,
  'tightConjunctions': instance.tightConjunctions,
  'lagnaComparison': instance.lagnaComparison,
};

_SynastryBirthInfoResponse _$SynastryBirthInfoResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryBirthInfoResponse(
  date: json['date'] as String,
  time: json['time'] as String,
  place: json['place'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  timezone: json['timezone'] as String,
);

Map<String, dynamic> _$SynastryBirthInfoResponseToJson(
  _SynastryBirthInfoResponse instance,
) => <String, dynamic>{
  'date': instance.date,
  'time': instance.time,
  'place': instance.place,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'timezone': instance.timezone,
};

_SynastryPartnerInfoResponse _$SynastryPartnerInfoResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryPartnerInfoResponse(
  birthInfo: SynastryBirthInfoResponse.fromJson(
    json['birthInfo'] as Map<String, dynamic>,
  ),
  ascSign: json['ascSign'] as String,
);

Map<String, dynamic> _$SynastryPartnerInfoResponseToJson(
  _SynastryPartnerInfoResponse instance,
) => <String, dynamic>{
  'birthInfo': instance.birthInfo,
  'ascSign': instance.ascSign,
};

_SynastryResultResponse _$SynastryResultResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryResultResponse(
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  partnerA: SynastryPartnerInfoResponse.fromJson(
    json['partnerA'] as Map<String, dynamic>,
  ),
  partnerB: SynastryPartnerInfoResponse.fromJson(
    json['partnerB'] as Map<String, dynamic>,
  ),
  ashtaKoota: SynastryAshtaKootaResponse.fromJson(
    json['ashtaKoota'] as Map<String, dynamic>,
  ),
  synastry: SynastryFactsResponse.fromJson(
    json['synastry'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$SynastryResultResponseToJson(
  _SynastryResultResponse instance,
) => <String, dynamic>{
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'partnerA': instance.partnerA,
  'partnerB': instance.partnerB,
  'ashtaKoota': instance.ashtaKoota,
  'synastry': instance.synastry,
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
