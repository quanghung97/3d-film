// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personalized_calendar_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PersonalizedCalendarResponse _$PersonalizedCalendarResponseFromJson(
  Map<String, dynamic> json,
) => _PersonalizedCalendarResponse(
  days:
      (json['days'] as List<dynamic>?)
          ?.map(
            (e) => PersonalizedCalendarDayResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const <PersonalizedCalendarDayResponse>[],
);

Map<String, dynamic> _$PersonalizedCalendarResponseToJson(
  _PersonalizedCalendarResponse instance,
) => <String, dynamic>{'days': instance.days};

_PersonalizedCalendarDayResponse _$PersonalizedCalendarDayResponseFromJson(
  Map<String, dynamic> json,
) => _PersonalizedCalendarDayResponse(
  date: json['date'] as String,
  personal: json['personal'] == null
      ? null
      : PersonalizedCalendarPersonalResponse.fromJson(
          json['personal'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$PersonalizedCalendarDayResponseToJson(
  _PersonalizedCalendarDayResponse instance,
) => <String, dynamic>{'date': instance.date, 'personal': instance.personal};

_PersonalizedCalendarPersonalResponse
_$PersonalizedCalendarPersonalResponseFromJson(Map<String, dynamic> json) =>
    _PersonalizedCalendarPersonalResponse(
      tag: $enumDecodeNullable(
        _$AstrologyTagEnumMap,
        json['tag'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      supportive: (json['supportive'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      cautions: (json['cautions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$PersonalizedCalendarPersonalResponseToJson(
  _PersonalizedCalendarPersonalResponse instance,
) => <String, dynamic>{
  'tag': _$AstrologyTagEnumMap[instance.tag],
  'supportive': instance.supportive,
  'cautions': instance.cautions,
};

const _$AstrologyTagEnumMap = {
  AstrologyTag.supportive: 'supportive',
  AstrologyTag.neutral: 'neutral',
  AstrologyTag.caution: 'caution',
};
