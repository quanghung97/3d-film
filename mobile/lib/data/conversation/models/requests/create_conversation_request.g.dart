// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_conversation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateConversationRequest _$CreateConversationRequestFromJson(
  Map<String, dynamic> json,
) => _CreateConversationRequest(
  clientMessageId: json['clientMessageId'] as String,
  message: json['message'] as String,
  language: json['language'] as String,
  mode: $enumDecode(_$ConversationModeEnumMap, json['mode']),
  readingVoice: $enumDecode(_$ReadingVoiceEnumEnumMap, json['readingVoice']),
  readingLength: $enumDecode(_$ReadingDepthEnumEnumMap, json['readingLength']),
  currentLatitude: (json['currentLatitude'] as num?)?.toDouble(),
  currentLongitude: (json['currentLongitude'] as num?)?.toDouble(),
);

Map<String, dynamic> _$CreateConversationRequestToJson(
  _CreateConversationRequest instance,
) => <String, dynamic>{
  'clientMessageId': instance.clientMessageId,
  'message': instance.message,
  'language': instance.language,
  'mode': _$ConversationModeEnumMap[instance.mode]!,
  'readingVoice': _$ReadingVoiceEnumEnumMap[instance.readingVoice]!,
  'readingLength': _$ReadingDepthEnumEnumMap[instance.readingLength]!,
  'currentLatitude': ?instance.currentLatitude,
  'currentLongitude': ?instance.currentLongitude,
};

const _$ConversationModeEnumMap = {
  ConversationMode.western: 'western',
  ConversationMode.vedic: 'vedic',
};

const _$ReadingVoiceEnumEnumMap = {
  ReadingVoiceEnum.digitalSoulmate: 'digital_soulmate',
  ReadingVoiceEnum.warmFriend: 'warm_friend',
  ReadingVoiceEnum.practicalCoach: 'practical_coach',
  ReadingVoiceEnum.classicJyotishi: 'classic_jyotishi',
  ReadingVoiceEnum.poeticStoryteller: 'poetic_storyteller',
  ReadingVoiceEnum.beginnerFriendly: 'beginner_friendly',
};

const _$ReadingDepthEnumEnumMap = {
  ReadingDepthEnum.brief: 'brief',
  ReadingDepthEnum.balanced: 'balanced',
  ReadingDepthEnum.deep: 'deep',
};
