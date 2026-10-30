// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personalized_calendar_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PersonalizedCalendarRequest _$PersonalizedCalendarRequestFromJson(
  Map<String, dynamic> json,
) => _PersonalizedCalendarRequest(
  from: json['from'] as String,
  to: json['to'] as String,
  mode: $enumDecode(_$AstrologyModeEnumMap, json['mode']),
  language: json['language'] as String,
  currentTimezone: json['currentTimezone'] as String?,
);

Map<String, dynamic> _$PersonalizedCalendarRequestToJson(
  _PersonalizedCalendarRequest instance,
) => <String, dynamic>{
  'from': instance.from,
  'to': instance.to,
  'mode': _$AstrologyModeEnumMap[instance.mode]!,
  'language': instance.language,
  'currentTimezone': ?instance.currentTimezone,
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
