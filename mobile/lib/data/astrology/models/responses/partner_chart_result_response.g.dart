// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_chart_result_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VedicPartnerChartResultResponse _$VedicPartnerChartResultResponseFromJson(
  Map<String, dynamic> json,
) => VedicPartnerChartResultResponse(
  isEnrichment: json['isEnrichment'] as bool?,
  birthInfo: json['birthInfo'] == null
      ? null
      : PartnerChartBirthInfoResponse.fromJson(
          json['birthInfo'] as Map<String, dynamic>,
        ),
  moonLongitude: (json['moonLongitude'] as num?)?.toDouble(),
  ascendant: json['ascendant'] == null
      ? null
      : VedicPartnerChartAscendantResponse.fromJson(
          json['ascendant'] as Map<String, dynamic>,
        ),
  houses: (json['houses'] as List<dynamic>?)
      ?.map(
        (e) =>
            VedicPartnerChartHouseResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  dasha: json['dasha'] == null
      ? null
      : PartnerChartDashaResponse.fromJson(
          json['dasha'] as Map<String, dynamic>,
        ),
  varga: (json['varga'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(
      k,
      (e as Map<String, dynamic>).map(
        (k, e) => MapEntry(
          k,
          PartnerChartVargaPositionResponse.fromJson(e as Map<String, dynamic>),
        ),
      ),
    ),
  ),
  $type: json['mode'] as String?,
);

Map<String, dynamic> _$VedicPartnerChartResultResponseToJson(
  VedicPartnerChartResultResponse instance,
) => <String, dynamic>{
  'isEnrichment': instance.isEnrichment,
  'birthInfo': instance.birthInfo,
  'moonLongitude': instance.moonLongitude,
  'ascendant': instance.ascendant,
  'houses': instance.houses,
  'dasha': instance.dasha,
  'varga': instance.varga,
  'mode': instance.$type,
};

WesternPartnerChartResultResponse _$WesternPartnerChartResultResponseFromJson(
  Map<String, dynamic> json,
) => WesternPartnerChartResultResponse(
  isEnrichment: json['isEnrichment'] as bool?,
  birthInfo: json['birthInfo'] == null
      ? null
      : PartnerChartBirthInfoResponse.fromJson(
          json['birthInfo'] as Map<String, dynamic>,
        ),
  moonLongitude: (json['moonLongitude'] as num?)?.toDouble(),
  ascendant: json['ascendant'] == null
      ? null
      : WesternPartnerChartAscendantResponse.fromJson(
          json['ascendant'] as Map<String, dynamic>,
        ),
  houses: (json['houses'] as List<dynamic>?)
      ?.map(
        (e) => WesternPartnerChartHouseResponse.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
  period: json['period'] == null
      ? null
      : PartnerChartPeriodResponse.fromJson(
          json['period'] as Map<String, dynamic>,
        ),
  harmonicCharts: (json['harmonicCharts'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(
      k,
      (e as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, e as Map<String, dynamic>),
      ),
    ),
  ),
  $type: json['mode'] as String?,
);

Map<String, dynamic> _$WesternPartnerChartResultResponseToJson(
  WesternPartnerChartResultResponse instance,
) => <String, dynamic>{
  'isEnrichment': instance.isEnrichment,
  'birthInfo': instance.birthInfo,
  'moonLongitude': instance.moonLongitude,
  'ascendant': instance.ascendant,
  'houses': instance.houses,
  'period': instance.period,
  'harmonicCharts': instance.harmonicCharts,
  'mode': instance.$type,
};

_PartnerChartBirthInfoResponse _$PartnerChartBirthInfoResponseFromJson(
  Map<String, dynamic> json,
) => _PartnerChartBirthInfoResponse(
  date: json['date'] as String?,
  time: json['time'] as String?,
  place: json['place'] as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  timezone: json['timezone'] as String?,
  gender: $enumDecodeNullable(_$SynastryProfileGenderEnumMap, json['gender']),
);

Map<String, dynamic> _$PartnerChartBirthInfoResponseToJson(
  _PartnerChartBirthInfoResponse instance,
) => <String, dynamic>{
  'date': instance.date,
  'time': instance.time,
  'place': instance.place,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'timezone': instance.timezone,
  'gender': _$SynastryProfileGenderEnumMap[instance.gender],
};

const _$SynastryProfileGenderEnumMap = {
  SynastryProfileGender.male: 'male',
  SynastryProfileGender.female: 'female',
  SynastryProfileGender.other: 'other',
};

_PartnerChartAspectResponse _$PartnerChartAspectResponseFromJson(
  Map<String, dynamic> json,
) => _PartnerChartAspectResponse(
  planet: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['planet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  houseCount: (json['houseCount'] as num?)?.toInt(),
  strength: json['strength'] as String?,
);

Map<String, dynamic> _$PartnerChartAspectResponseToJson(
  _PartnerChartAspectResponse instance,
) => <String, dynamic>{
  'planet': _$AstrologyPlanetEnumMap[instance.planet],
  'houseCount': instance.houseCount,
  'strength': instance.strength,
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

_VedicPartnerChartPlanetResponse _$VedicPartnerChartPlanetResponseFromJson(
  Map<String, dynamic> json,
) => _VedicPartnerChartPlanetResponse(
  planet: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['planet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  sign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  degree: json['degree'] as String?,
  motion: $enumDecodeNullable(
    _$PartnerChartPlanetMotionEnumMap,
    json['motion'],
  ),
  speed: json['speed'] as String?,
  status: json['status'] as String?,
  statusCategory: json['statusCategory'] as String?,
  isCombust: json['isCombust'] as bool?,
  combustType: json['combustType'] as String?,
  sunDistance: (json['sunDistance'] as num?)?.toDouble(),
  sanskrit: json['sanskrit'] as String?,
  nakshatra: json['nakshatra'] as String?,
  nakshatraLord: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['nakshatraLord'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  pada: (json['pada'] as num?)?.toInt(),
  avastha: json['avastha'] as String?,
  isVargottama: json['isVargottama'] as bool?,
);

Map<String, dynamic> _$VedicPartnerChartPlanetResponseToJson(
  _VedicPartnerChartPlanetResponse instance,
) => <String, dynamic>{
  'planet': _$AstrologyPlanetEnumMap[instance.planet],
  'sign': _$ZodiacSignEnumMap[instance.sign],
  'degree': instance.degree,
  'motion': _$PartnerChartPlanetMotionEnumMap[instance.motion],
  'speed': instance.speed,
  'status': instance.status,
  'statusCategory': instance.statusCategory,
  'isCombust': instance.isCombust,
  'combustType': instance.combustType,
  'sunDistance': instance.sunDistance,
  'sanskrit': instance.sanskrit,
  'nakshatra': instance.nakshatra,
  'nakshatraLord': _$AstrologyPlanetEnumMap[instance.nakshatraLord],
  'pada': instance.pada,
  'avastha': instance.avastha,
  'isVargottama': instance.isVargottama,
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

const _$PartnerChartPlanetMotionEnumMap = {
  PartnerChartPlanetMotion.retrograde: 'R',
  PartnerChartPlanetMotion.direct: 'D',
};

_WesternPartnerChartPlanetResponse _$WesternPartnerChartPlanetResponseFromJson(
  Map<String, dynamic> json,
) => _WesternPartnerChartPlanetResponse(
  planet: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['planet'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  sign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  degree: json['degree'] as String?,
  motion: $enumDecodeNullable(
    _$PartnerChartPlanetMotionEnumMap,
    json['motion'],
  ),
  speed: json['speed'] as String?,
  status: json['status'] as String?,
  statusCategory: json['statusCategory'] as String?,
  isCombust: json['isCombust'] as bool?,
  combustType: json['combustType'] as String?,
  sunDistance: (json['sunDistance'] as num?)?.toDouble(),
  lunarMansion: json['lunarMansion'] as String?,
  mansionLord: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['mansionLord'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  mansionQuarter: (json['mansionQuarter'] as num?)?.toInt(),
  maturityStage: json['maturityStage'] as String?,
  isChartConsistent: json['isChartConsistent'] as bool?,
);

Map<String, dynamic> _$WesternPartnerChartPlanetResponseToJson(
  _WesternPartnerChartPlanetResponse instance,
) => <String, dynamic>{
  'planet': _$AstrologyPlanetEnumMap[instance.planet],
  'sign': _$ZodiacSignEnumMap[instance.sign],
  'degree': instance.degree,
  'motion': _$PartnerChartPlanetMotionEnumMap[instance.motion],
  'speed': instance.speed,
  'status': instance.status,
  'statusCategory': instance.statusCategory,
  'isCombust': instance.isCombust,
  'combustType': instance.combustType,
  'sunDistance': instance.sunDistance,
  'lunarMansion': instance.lunarMansion,
  'mansionLord': _$AstrologyPlanetEnumMap[instance.mansionLord],
  'mansionQuarter': instance.mansionQuarter,
  'maturityStage': instance.maturityStage,
  'isChartConsistent': instance.isChartConsistent,
};

_VedicPartnerChartAscendantResponse
_$VedicPartnerChartAscendantResponseFromJson(Map<String, dynamic> json) =>
    _VedicPartnerChartAscendantResponse(
      degree: json['degree'] as String?,
      sign: $enumDecodeNullable(
        _$ZodiacSignEnumMap,
        json['sign'],
        unknownValue: ZodiacSign.unknown,
      ),
      nakshatra: json['nakshatra'] as String?,
      nakshatraLord: $enumDecodeNullable(
        _$AstrologyPlanetEnumMap,
        json['nakshatraLord'],
        unknownValue: AstrologyPlanet.unknown,
      ),
      pada: (json['pada'] as num?)?.toInt(),
    );

Map<String, dynamic> _$VedicPartnerChartAscendantResponseToJson(
  _VedicPartnerChartAscendantResponse instance,
) => <String, dynamic>{
  'degree': instance.degree,
  'sign': _$ZodiacSignEnumMap[instance.sign],
  'nakshatra': instance.nakshatra,
  'nakshatraLord': _$AstrologyPlanetEnumMap[instance.nakshatraLord],
  'pada': instance.pada,
};

_WesternPartnerChartAscendantResponse
_$WesternPartnerChartAscendantResponseFromJson(Map<String, dynamic> json) =>
    _WesternPartnerChartAscendantResponse(
      degree: json['degree'] as String?,
      sign: $enumDecodeNullable(
        _$ZodiacSignEnumMap,
        json['sign'],
        unknownValue: ZodiacSign.unknown,
      ),
      lunarMansion: json['lunarMansion'] as String?,
      mansionLord: $enumDecodeNullable(
        _$AstrologyPlanetEnumMap,
        json['mansionLord'],
        unknownValue: AstrologyPlanet.unknown,
      ),
      mansionQuarter: (json['mansionQuarter'] as num?)?.toInt(),
    );

Map<String, dynamic> _$WesternPartnerChartAscendantResponseToJson(
  _WesternPartnerChartAscendantResponse instance,
) => <String, dynamic>{
  'degree': instance.degree,
  'sign': _$ZodiacSignEnumMap[instance.sign],
  'lunarMansion': instance.lunarMansion,
  'mansionLord': _$AstrologyPlanetEnumMap[instance.mansionLord],
  'mansionQuarter': instance.mansionQuarter,
};

_VedicPartnerChartHouseResponse _$VedicPartnerChartHouseResponseFromJson(
  Map<String, dynamic> json,
) => _VedicPartnerChartHouseResponse(
  house: (json['house'] as num?)?.toInt(),
  sanskrit: json['sanskrit'] as String?,
  meaning: json['meaning'] as String?,
  sign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  houseLord: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['houseLord'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  planets: (json['planets'] as List<dynamic>?)
      ?.map(
        (e) =>
            VedicPartnerChartPlanetResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  aspectedBy: (json['aspectedBy'] as List<dynamic>?)
      ?.map(
        (e) => PartnerChartAspectResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  ascendant: json['ascendant'] as String?,
  ascendantSign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['ascendantSign'],
    unknownValue: ZodiacSign.unknown,
  ),
  ascendantNakshatra: json['ascendantNakshatra'] as String?,
  ascendantNakshatraLord: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['ascendantNakshatraLord'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  ascendantPada: (json['ascendantPada'] as num?)?.toInt(),
);

Map<String, dynamic> _$VedicPartnerChartHouseResponseToJson(
  _VedicPartnerChartHouseResponse instance,
) => <String, dynamic>{
  'house': instance.house,
  'sanskrit': instance.sanskrit,
  'meaning': instance.meaning,
  'sign': _$ZodiacSignEnumMap[instance.sign],
  'houseLord': _$AstrologyPlanetEnumMap[instance.houseLord],
  'planets': instance.planets,
  'aspectedBy': instance.aspectedBy,
  'ascendant': instance.ascendant,
  'ascendantSign': _$ZodiacSignEnumMap[instance.ascendantSign],
  'ascendantNakshatra': instance.ascendantNakshatra,
  'ascendantNakshatraLord':
      _$AstrologyPlanetEnumMap[instance.ascendantNakshatraLord],
  'ascendantPada': instance.ascendantPada,
};

_WesternPartnerChartHouseResponse _$WesternPartnerChartHouseResponseFromJson(
  Map<String, dynamic> json,
) => _WesternPartnerChartHouseResponse(
  house: (json['house'] as num?)?.toInt(),
  meaning: json['meaning'] as String?,
  sign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  houseLord: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['houseLord'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  planets: (json['planets'] as List<dynamic>?)
      ?.map(
        (e) => WesternPartnerChartPlanetResponse.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
  aspectedBy: (json['aspectedBy'] as List<dynamic>?)
      ?.map(
        (e) => PartnerChartAspectResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  ascendant: json['ascendant'] as String?,
  ascendantSign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['ascendantSign'],
    unknownValue: ZodiacSign.unknown,
  ),
  ascendantMansion: json['ascendantMansion'] as String?,
  ascendantMansionLord: $enumDecodeNullable(
    _$AstrologyPlanetEnumMap,
    json['ascendantMansionLord'],
    unknownValue: AstrologyPlanet.unknown,
  ),
  ascendantQuarter: (json['ascendantQuarter'] as num?)?.toInt(),
);

Map<String, dynamic> _$WesternPartnerChartHouseResponseToJson(
  _WesternPartnerChartHouseResponse instance,
) => <String, dynamic>{
  'house': instance.house,
  'meaning': instance.meaning,
  'sign': _$ZodiacSignEnumMap[instance.sign],
  'houseLord': _$AstrologyPlanetEnumMap[instance.houseLord],
  'planets': instance.planets,
  'aspectedBy': instance.aspectedBy,
  'ascendant': instance.ascendant,
  'ascendantSign': _$ZodiacSignEnumMap[instance.ascendantSign],
  'ascendantMansion': instance.ascendantMansion,
  'ascendantMansionLord':
      _$AstrologyPlanetEnumMap[instance.ascendantMansionLord],
  'ascendantQuarter': instance.ascendantQuarter,
};

_PartnerChartVargaPositionResponse _$PartnerChartVargaPositionResponseFromJson(
  Map<String, dynamic> json,
) => _PartnerChartVargaPositionResponse(
  sign: $enumDecodeNullable(
    _$ZodiacSignEnumMap,
    json['sign'],
    unknownValue: ZodiacSign.unknown,
  ),
  signIndex: (json['signIndex'] as num?)?.toInt(),
  houseFromLagna: (json['houseFromLagna'] as num?)?.toInt(),
);

Map<String, dynamic> _$PartnerChartVargaPositionResponseToJson(
  _PartnerChartVargaPositionResponse instance,
) => <String, dynamic>{
  'sign': _$ZodiacSignEnumMap[instance.sign],
  'signIndex': instance.signIndex,
  'houseFromLagna': instance.houseFromLagna,
};

_PartnerChartDashaResponse _$PartnerChartDashaResponseFromJson(
  Map<String, dynamic> json,
) => _PartnerChartDashaResponse(
  vimshottariDasha: json['vimshottariDasha'] == null
      ? null
      : PartnerChartVimshottariDashaResponse.fromJson(
          json['vimshottariDasha'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$PartnerChartDashaResponseToJson(
  _PartnerChartDashaResponse instance,
) => <String, dynamic>{'vimshottariDasha': instance.vimshottariDasha};

_PartnerChartVimshottariDashaResponse
_$PartnerChartVimshottariDashaResponseFromJson(Map<String, dynamic> json) =>
    _PartnerChartVimshottariDashaResponse(
      currentDasha: json['currentDasha'] as Map<String, dynamic>?,
      mahadashas: (json['mahadashas'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$PartnerChartVimshottariDashaResponseToJson(
  _PartnerChartVimshottariDashaResponse instance,
) => <String, dynamic>{
  'currentDasha': instance.currentDasha,
  'mahadashas': instance.mahadashas,
};

_PartnerChartPeriodResponse _$PartnerChartPeriodResponseFromJson(
  Map<String, dynamic> json,
) => _PartnerChartPeriodResponse(
  planetaryPeriods: json['planetaryPeriods'] == null
      ? null
      : PartnerChartPlanetaryPeriodsResponse.fromJson(
          json['planetaryPeriods'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$PartnerChartPeriodResponseToJson(
  _PartnerChartPeriodResponse instance,
) => <String, dynamic>{'planetaryPeriods': instance.planetaryPeriods};

_PartnerChartPlanetaryPeriodsResponse
_$PartnerChartPlanetaryPeriodsResponseFromJson(Map<String, dynamic> json) =>
    _PartnerChartPlanetaryPeriodsResponse(
      currentPeriod: json['currentPeriod'] as Map<String, dynamic>?,
      majorPeriods: (json['majorPeriods'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$PartnerChartPlanetaryPeriodsResponseToJson(
  _PartnerChartPlanetaryPeriodsResponse instance,
) => <String, dynamic>{
  'currentPeriod': instance.currentPeriod,
  'majorPeriods': instance.majorPeriods,
};
