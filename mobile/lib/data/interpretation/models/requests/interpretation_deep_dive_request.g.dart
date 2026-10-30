// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interpretation_deep_dive_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InterpretationDeepDiveRequest _$InterpretationDeepDiveRequestFromJson(
  Map<String, dynamic> json,
) => InterpretationDeepDiveRequest(
  domain: $enumDecode(_$InterpretationDomainEnumMap, json['domain']),
  personaId: $enumDecode(_$ConversationPersonaEnumMap, json['personaId']),
  scope: $enumDecodeNullable(_$InterpretationTimeScopeEnumMap, json['scope']),
  date: json['date'] as String?,
  mode: $enumDecodeNullable(_$AstrologyModeEnumMap, json['mode']),
  language: $enumDecodeNullable(
    _$ConversationLanguageEnumMap,
    json['language'],
  ),
);

Map<String, dynamic> _$InterpretationDeepDiveRequestToJson(
  InterpretationDeepDiveRequest instance,
) => <String, dynamic>{
  'domain': _$InterpretationDomainEnumMap[instance.domain]!,
  'scope': ?_$InterpretationTimeScopeEnumMap[instance.scope],
  'date': ?instance.date,
  'personaId': _$ConversationPersonaEnumMap[instance.personaId]!,
  'mode': ?_$AstrologyModeEnumMap[instance.mode],
  'language': ?_$ConversationLanguageEnumMap[instance.language],
};

const _$InterpretationDomainEnumMap = {
  InterpretationDomain.summary: 'summary',
  InterpretationDomain.health: 'health',
  InterpretationDomain.career: 'career',
  InterpretationDomain.finance: 'finance',
  InterpretationDomain.love: 'love',
  InterpretationDomain.spiritual: 'spiritual',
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

const _$InterpretationTimeScopeEnumMap = {
  InterpretationTimeScope.day: 'day',
  InterpretationTimeScope.week: 'week',
  InterpretationTimeScope.month: 'month',
  InterpretationTimeScope.year: 'year',
  InterpretationTimeScope.allTime: 'all_time',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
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
