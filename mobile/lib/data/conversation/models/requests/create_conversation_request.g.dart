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
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  readingVoice: $enumDecode(_$ReadingVoiceEnumEnumMap, json['readingVoice']),
  readingLength: $enumDecode(_$ReadingDepthEnumEnumMap, json['readingLength']),
  currentLatitude: (json['currentLatitude'] as num?)?.toDouble(),
  currentLongitude: (json['currentLongitude'] as num?)?.toDouble(),
  transit: json['transit'] == null
      ? null
      : ConversationTransitRequest.fromJson(
          json['transit'] as Map<String, dynamic>,
        ),
  quote: json['quote'] as String?,
);

Map<String, dynamic> _$CreateConversationRequestToJson(
  _CreateConversationRequest instance,
) => <String, dynamic>{
  'clientMessageId': instance.clientMessageId,
  'message': instance.message,
  'language': instance.language,
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'readingVoice': _$ReadingVoiceEnumEnumMap[instance.readingVoice]!,
  'readingLength': _$ReadingDepthEnumEnumMap[instance.readingLength]!,
  'currentLatitude': ?instance.currentLatitude,
  'currentLongitude': ?instance.currentLongitude,
  'transit': ?instance.transit?.toJson(),
  'quote': ?instance.quote,
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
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
