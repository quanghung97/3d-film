// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_interpretation_preferences_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateInterpretationPreferencesRequest
_$UpdateInterpretationPreferencesRequestFromJson(Map<String, dynamic> json) =>
    UpdateInterpretationPreferencesRequest(
      readingVoice: $enumDecodeNullable(
        _$ReadingVoiceEnumEnumMap,
        json['reading_voice'],
      ),
      readingDepth: $enumDecodeNullable(
        _$ReadingDepthEnumEnumMap,
        json['reading_depth'],
      ),
      mode: $enumDecodeNullable(_$AstrologyModeEnumMap, json['mode']),
    );

Map<String, dynamic> _$UpdateInterpretationPreferencesRequestToJson(
  UpdateInterpretationPreferencesRequest instance,
) => <String, dynamic>{
  'reading_voice': ?_$ReadingVoiceEnumEnumMap[instance.readingVoice],
  'reading_depth': ?_$ReadingDepthEnumEnumMap[instance.readingDepth],
  'mode': ?_$AstrologyModeEnumMap[instance.mode],
};

const _$ReadingVoiceEnumEnumMap = {
  ReadingVoiceEnum.beginnerFriendly: 'beginner_friendly',
  ReadingVoiceEnum.digitalSoulmate: 'digital_soulmate',
  ReadingVoiceEnum.warmFriend: 'warm_friend',
  ReadingVoiceEnum.practicalCoach: 'practical_coach',
  ReadingVoiceEnum.classicJyotishi: 'classic_jyotishi',
  ReadingVoiceEnum.poeticStoryteller: 'poetic_storyteller',
};

const _$ReadingDepthEnumEnumMap = {
  ReadingDepthEnum.brief: 'brief',
  ReadingDepthEnum.balanced: 'balanced',
  ReadingDepthEnum.deep: 'deep',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
