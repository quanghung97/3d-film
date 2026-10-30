// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_settings_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationSettingsResponse _$ConversationSettingsResponseFromJson(
  Map<String, dynamic> json,
) => _ConversationSettingsResponse(
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  personaId: $enumDecode(_$ConversationPersonaEnumMap, json['personaId']),
  language: $enumDecode(_$ConversationLanguageEnumMap, json['language']),
  currentLatitude: (json['currentLatitude'] as num?)?.toDouble(),
  currentLongitude: (json['currentLongitude'] as num?)?.toDouble(),
);

Map<String, dynamic> _$ConversationSettingsResponseToJson(
  _ConversationSettingsResponse instance,
) => <String, dynamic>{
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'personaId': _$ConversationPersonaEnumMap[instance.personaId]!,
  'language': _$ConversationLanguageEnumMap[instance.language]!,
  'currentLatitude': instance.currentLatitude,
  'currentLongitude': instance.currentLongitude,
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};

const _$ConversationPersonaEnumMap = {
  ConversationPersona.digitalSoulmate: 'digital-soulmate',
  ConversationPersona.classicalJyotishi: 'classical-jyotishi',
  ConversationPersona.practicalCoach: 'practical-coach',
  ConversationPersona.poeticStoryteller: 'poetic-storyteller',
  ConversationPersona.warmFriend: 'warm-friend',
  ConversationPersona.beginnerFriendly: 'beginner-friendly',
  ConversationPersona.astroMentor: 'astro-mentor',
};

const _$ConversationLanguageEnumMap = {
  ConversationLanguage.en: 'en',
  ConversationLanguage.vi: 'vi',
  ConversationLanguage.es: 'es',
  ConversationLanguage.zh: 'zh',
  ConversationLanguage.fr: 'fr',
  ConversationLanguage.de: 'de',
  ConversationLanguage.pt: 'pt',
  ConversationLanguage.ja: 'ja',
  ConversationLanguage.ko: 'ko',
  ConversationLanguage.ru: 'ru',
  ConversationLanguage.it: 'it',
  ConversationLanguage.ar: 'ar',
  ConversationLanguage.hi: 'hi',
  ConversationLanguage.th: 'th',
  ConversationLanguage.id: 'id',
  ConversationLanguage.nl: 'nl',
  ConversationLanguage.pl: 'pl',
  ConversationLanguage.tr: 'tr',
};
