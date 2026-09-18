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
        _$ReadingLengthEnumEnumMap,
        json['reading_depth'],
      ),
    );

Map<String, dynamic> _$UpdateInterpretationPreferencesRequestToJson(
  UpdateInterpretationPreferencesRequest instance,
) => <String, dynamic>{
  'reading_voice': ?_$ReadingVoiceEnumEnumMap[instance.readingVoice],
  'reading_depth': ?_$ReadingLengthEnumEnumMap[instance.readingDepth],
};

const _$ReadingVoiceEnumEnumMap = {
  ReadingVoiceEnum.digitalSoulmate: 'digital_soulmate',
  ReadingVoiceEnum.warmFriend: 'warm_friend',
  ReadingVoiceEnum.practicalCoach: 'practical_coach',
  ReadingVoiceEnum.classicJyotishi: 'classic_jyotishi',
  ReadingVoiceEnum.poeticStoryteller: 'poetic_storyteller',
  ReadingVoiceEnum.beginnerFriendly: 'beginner_friendly',
};

const _$ReadingLengthEnumEnumMap = {
  ReadingLengthEnum.brief: 'brief',
  ReadingLengthEnum.balanced: 'balanced',
  ReadingLengthEnum.deep: 'deep',
};
