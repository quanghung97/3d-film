// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interpretation_deep_dive_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InterpretationDeepDiveRequest _$InterpretationDeepDiveRequestFromJson(
  Map<String, dynamic> json,
) => InterpretationDeepDiveRequest(
  domain: $enumDecode(_$InterpretationDomainEnumMap, json['domain']),
  scope: $enumDecode(_$InterpretationTimeScopeEnumMap, json['scope']),
  date: json['date'] as String,
  mode: $enumDecodeNullable(_$ConversationModeEnumMap, json['mode']),
);

Map<String, dynamic> _$InterpretationDeepDiveRequestToJson(
  InterpretationDeepDiveRequest instance,
) => <String, dynamic>{
  'domain': _$InterpretationDomainEnumMap[instance.domain]!,
  'scope': _$InterpretationTimeScopeEnumMap[instance.scope]!,
  'date': instance.date,
  'mode': ?_$ConversationModeEnumMap[instance.mode],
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
};

const _$ConversationModeEnumMap = {
  ConversationMode.western: 'western',
  ConversationMode.vedic: 'vedic',
};
