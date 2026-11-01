// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'synastry_turn_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SynastryTurnResponse _$SynastryTurnResponseFromJson(
  Map<String, dynamic> json,
) => _SynastryTurnResponse(
  id: json['id'] as String,
  profileId: json['profileId'] as String,
  relationshipIntent: $enumDecode(
    _$SynastryRelationshipIntentEnumMap,
    json['relationshipIntent'],
  ),
  astrologyMode: $enumDecode(_$AstrologyModeEnumMap, json['astrologyMode']),
  dashaWindowPreset: $enumDecode(
    _$SynastryWindowPresetEnumMap,
    json['dashaWindowPreset'],
  ),
  status: $enumDecode(_$SynastryTurnStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  contentAccess: $enumDecodeNullable(
    _$SynastryContentAccessEnumMap,
    json['contentAccess'],
  ),
  progressPercent: (json['progressPercent'] as num?)?.toInt() ?? 0,
  resultText: json['resultText'] as String?,
  result: json['result'] == null
      ? null
      : SynastryResultResponse.fromJson(json['result'] as Map<String, dynamic>),
  dashaTimeline: json['dashaTimeline'] == null
      ? null
      : SynastryDashaTimelineResponse.fromJson(
          json['dashaTimeline'] as Map<String, dynamic>,
        ),
  answeredAt: json['answeredAt'] == null
      ? null
      : DateTime.parse(json['answeredAt'] as String),
  envelopeOpenedAt: json['envelopeOpenedAt'] == null
      ? null
      : DateTime.parse(json['envelopeOpenedAt'] as String),
);

Map<String, dynamic> _$SynastryTurnResponseToJson(
  _SynastryTurnResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'profileId': instance.profileId,
  'relationshipIntent':
      _$SynastryRelationshipIntentEnumMap[instance.relationshipIntent]!,
  'astrologyMode': _$AstrologyModeEnumMap[instance.astrologyMode]!,
  'dashaWindowPreset':
      _$SynastryWindowPresetEnumMap[instance.dashaWindowPreset]!,
  'status': _$SynastryTurnStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'contentAccess': _$SynastryContentAccessEnumMap[instance.contentAccess],
  'progressPercent': instance.progressPercent,
  'resultText': instance.resultText,
  'result': instance.result,
  'dashaTimeline': instance.dashaTimeline,
  'answeredAt': instance.answeredAt?.toIso8601String(),
  'envelopeOpenedAt': instance.envelopeOpenedAt?.toIso8601String(),
};

const _$SynastryRelationshipIntentEnumMap = {
  SynastryRelationshipIntent.love: 'love',
  SynastryRelationshipIntent.friendship: 'friendship',
  SynastryRelationshipIntent.partnership: 'partnership',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};

const _$SynastryWindowPresetEnumMap = {
  SynastryWindowPreset.oneYear: '1y',
  SynastryWindowPreset.threeYears: '3y',
  SynastryWindowPreset.sevenYears: '7y',
};

const _$SynastryTurnStatusEnumMap = {
  SynastryTurnStatus.pending: 'pending',
  SynastryTurnStatus.answeredSealed: 'answered_sealed',
  SynastryTurnStatus.answeredOpened: 'answered_opened',
  SynastryTurnStatus.answeredLocked: 'answered_locked',
  SynastryTurnStatus.failed: 'failed',
};

const _$SynastryContentAccessEnumMap = {
  SynastryContentAccess.preview: 'preview',
  SynastryContentAccess.sealed: 'sealed',
  SynastryContentAccess.full: 'full',
  SynastryContentAccess.locked: 'locked',
};
