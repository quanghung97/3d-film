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
  readingVoice: $enumDecode(_$ReadingVoiceEnumEnumMap, json['readingVoice']),
  astrologyMode: $enumDecode(_$AstrologyModeEnumMap, json['astrologyMode']),
  dashaWindowPreset: $enumDecode(
    _$SynastryWindowPresetEnumMap,
    json['dashaWindowPreset'],
  ),
  language: json['language'] as String?,
);

Map<String, dynamic> _$CreateSynastryTurnRequestToJson(
  _CreateSynastryTurnRequest instance,
) => <String, dynamic>{
  'profileId': instance.profileId,
  'relationshipIntent':
      _$SynastryRelationshipIntentEnumMap[instance.relationshipIntent]!,
  'readingVoice': _$ReadingVoiceEnumEnumMap[instance.readingVoice]!,
  'astrologyMode': _$AstrologyModeEnumMap[instance.astrologyMode]!,
  'dashaWindowPreset':
      _$SynastryWindowPresetEnumMap[instance.dashaWindowPreset]!,
  'language': ?instance.language,
};

const _$SynastryRelationshipIntentEnumMap = {
  SynastryRelationshipIntent.love: 'love',
  SynastryRelationshipIntent.friendship: 'friendship',
  SynastryRelationshipIntent.partnership: 'partnership',
};

const _$ReadingVoiceEnumEnumMap = {
  ReadingVoiceEnum.beginnerFriendly: 'beginner_friendly',
  ReadingVoiceEnum.digitalSoulmate: 'digital_soulmate',
  ReadingVoiceEnum.warmFriend: 'warm_friend',
  ReadingVoiceEnum.practicalCoach: 'practical_coach',
  ReadingVoiceEnum.classicJyotishi: 'classic_jyotishi',
  ReadingVoiceEnum.poeticStoryteller: 'poetic_storyteller',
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
