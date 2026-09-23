// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_synastry_turn_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateSynastryTurnRequest _$CreateSynastryTurnRequestFromJson(
  Map<String, dynamic> json,
) => _CreateSynastryTurnRequest(
  profileId: json['profileId'] as String,
  relationshipIntent: $enumDecode(
    _$SynastryRelationshipIntentEnumMap,
    json['relationshipIntent'],
  ),
  astrologyMode: $enumDecode(
    _$SynastryAstrologyModeEnumMap,
    json['astrologyMode'],
  ),
  dashaWindowPreset: $enumDecode(
    _$SynastryWindowPresetEnumMap,
    json['dashaWindowPreset'],
  ),
);

Map<String, dynamic> _$CreateSynastryTurnRequestToJson(
  _CreateSynastryTurnRequest instance,
) => <String, dynamic>{
  'profileId': instance.profileId,
  'relationshipIntent':
      _$SynastryRelationshipIntentEnumMap[instance.relationshipIntent]!,
  'astrologyMode': _$SynastryAstrologyModeEnumMap[instance.astrologyMode]!,
  'dashaWindowPreset':
      _$SynastryWindowPresetEnumMap[instance.dashaWindowPreset]!,
};

const _$SynastryRelationshipIntentEnumMap = {
  SynastryRelationshipIntent.love: 'love',
  SynastryRelationshipIntent.friendship: 'friendship',
  SynastryRelationshipIntent.partnership: 'partnership',
};

const _$SynastryAstrologyModeEnumMap = {
  SynastryAstrologyMode.western: 'western',
  SynastryAstrologyMode.vedic: 'vedic',
};

const _$SynastryWindowPresetEnumMap = {
  SynastryWindowPreset.oneYear: '1y',
  SynastryWindowPreset.threeYears: '3y',
  SynastryWindowPreset.sevenYears: '7y',
};
