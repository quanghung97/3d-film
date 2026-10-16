// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'synastry_dasha_timeline_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SynastryDashaEventResponse _$SynastryDashaEventResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryDashaEventResponse(
  kind: $enumDecode(_$SynastryDashaEventKindEnumMap, json['kind']),
  planet: json['planet'] as String,
  occursAtUtc: json['occursAtUtc'] as String,
  detail: json['detail'] as String,
);

Map<String, dynamic> _$SynastryDashaEventResponseToJson(
  _SynastryDashaEventResponse instance,
) => <String, dynamic>{
  'kind': _$SynastryDashaEventKindEnumMap[instance.kind]!,
  'planet': instance.planet,
  'occursAtUtc': instance.occursAtUtc,
  'detail': instance.detail,
};

const _$SynastryDashaEventKindEnumMap = {
  SynastryDashaEventKind.aspect: 'aspect',
  SynastryDashaEventKind.station: 'station',
  SynastryDashaEventKind.ingress: 'ingress',
  SynastryDashaEventKind.nakshatraChange: 'nakshatra_change',
  SynastryDashaEventKind.padaChange: 'pada_change',
};

_SynastryDashaSignalsResponse _$SynastryDashaSignalsResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryDashaSignalsResponse(
  relationship: _stringValue(json['relationship']),
  strength: _stringValue(json['strength']),
  varga: _stringValue(json['varga']),
  eventDensity: (json['eventDensity'] as num?)?.toInt(),
);

Map<String, dynamic> _$SynastryDashaSignalsResponseToJson(
  _SynastryDashaSignalsResponse instance,
) => <String, dynamic>{
  'relationship': _stringValue(instance.relationship),
  'strength': _stringValue(instance.strength),
  'varga': _stringValue(instance.varga),
  'eventDensity': instance.eventDensity,
};

_SynastryDashaPointResponse _$SynastryDashaPointResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryDashaPointResponse(
  startDate: json['startDate'] as String,
  endDate: json['endDate'] as String,
  representativeDate: json['representativeDate'] as String,
  mahaLordA: json['mahaLordA'] as String,
  antarLordA: json['antarLordA'] as String,
  pratyantarLordA: json['pratyantarLordA'] as String,
  mahaLordB: json['mahaLordB'] as String,
  antarLordB: json['antarLordB'] as String,
  pratyantarLordB: json['pratyantarLordB'] as String,
  tag: $enumDecode(_$SynastryDashaTagEnumMap, json['tag']),
  score: json['score'] as num,
  signals: SynastryDashaSignalsResponse.fromJson(
    json['signals'] as Map<String, dynamic>,
  ),
  meaning: json['meaning'] as String?,
  events: (json['events'] as List<dynamic>?)
      ?.map(
        (e) => SynastryDashaEventResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$SynastryDashaPointResponseToJson(
  _SynastryDashaPointResponse instance,
) => <String, dynamic>{
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'representativeDate': instance.representativeDate,
  'mahaLordA': instance.mahaLordA,
  'antarLordA': instance.antarLordA,
  'pratyantarLordA': instance.pratyantarLordA,
  'mahaLordB': instance.mahaLordB,
  'antarLordB': instance.antarLordB,
  'pratyantarLordB': instance.pratyantarLordB,
  'tag': _$SynastryDashaTagEnumMap[instance.tag]!,
  'score': instance.score,
  'signals': instance.signals,
  'meaning': instance.meaning,
  'events': instance.events,
};

const _$SynastryDashaTagEnumMap = {
  SynastryDashaTag.supportive: 'supportive',
  SynastryDashaTag.neutral: 'neutral',
  SynastryDashaTag.caution: 'caution',
};

_SynastryDashaTimelineResponse _$SynastryDashaTimelineResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryDashaTimelineResponse(
  windowPreset: $enumDecode(
    _$SynastryWindowPresetEnumMap,
    json['windowPreset'],
  ),
  granularity: $enumDecode(
    _$SynastryDashaGranularityEnumMap,
    json['granularity'],
  ),
  anchorDate: json['anchorDate'] as String,
  from: json['from'] as String,
  to: json['to'] as String,
  points: (json['points'] as List<dynamic>)
      .map(
        (e) => SynastryDashaPointResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  mergedCount: (json['mergedCount'] as num?)?.toInt(),
);

Map<String, dynamic> _$SynastryDashaTimelineResponseToJson(
  _SynastryDashaTimelineResponse instance,
) => <String, dynamic>{
  'windowPreset': _$SynastryWindowPresetEnumMap[instance.windowPreset]!,
  'granularity': _$SynastryDashaGranularityEnumMap[instance.granularity]!,
  'anchorDate': instance.anchorDate,
  'from': instance.from,
  'to': instance.to,
  'points': instance.points,
  'mergedCount': instance.mergedCount,
};

const _$SynastryWindowPresetEnumMap = {
  SynastryWindowPreset.oneYear: '1y',
  SynastryWindowPreset.threeYears: '3y',
  SynastryWindowPreset.sevenYears: '7y',
};

const _$SynastryDashaGranularityEnumMap = {
  SynastryDashaGranularity.year: 'year',
  SynastryDashaGranularity.month: 'month',
};
