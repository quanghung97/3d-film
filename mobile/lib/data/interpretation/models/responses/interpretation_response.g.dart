// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interpretation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InterpretationResponse _$InterpretationResponseFromJson(
  Map<String, dynamic> json,
) => _InterpretationResponse(
  domain: $enumDecode(_$InterpretationDomainEnumMap, json['domain']),
  timeScope: $enumDecode(_$InterpretationTimeScopeEnumMap, json['timeScope']),
  scopeDate: json['scopeDate'] as String,
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  interpretationStyle: $enumDecode(
    _$ReadingVoiceEnumEnumMap,
    json['interpretationStyle'],
  ),
  interpretationLength: $enumDecode(
    _$ReadingDepthEnumEnumMap,
    json['interpretationLength'],
  ),
  content: json['content'] as String,
  generatedAt: DateTime.parse(json['generatedAt'] as String),
);

Map<String, dynamic> _$InterpretationResponseToJson(
  _InterpretationResponse instance,
) => <String, dynamic>{
  'domain': _$InterpretationDomainEnumMap[instance.domain]!,
  'timeScope': _$InterpretationTimeScopeEnumMap[instance.timeScope]!,
  'scopeDate': instance.scopeDate,
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'interpretationStyle':
      _$ReadingVoiceEnumEnumMap[instance.interpretationStyle]!,
  'interpretationLength':
      _$ReadingDepthEnumEnumMap[instance.interpretationLength]!,
  'content': instance.content,
  'generatedAt': instance.generatedAt.toIso8601String(),
};

const _$InterpretationDomainEnumMap = {
  InterpretationDomain.summary: 'summary',
  InterpretationDomain.health: 'health',
  InterpretationDomain.career: 'career',
  InterpretationDomain.finance: 'finance',
  InterpretationDomain.love: 'love',
  InterpretationDomain.spiritual: 'spiritual',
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
