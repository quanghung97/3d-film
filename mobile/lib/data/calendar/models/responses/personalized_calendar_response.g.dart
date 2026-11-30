// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personalized_calendar_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PersonalizedCalendarResponse _$PersonalizedCalendarResponseFromJson(
  Map<String, dynamic> json,
) => _PersonalizedCalendarResponse(
  days: (json['days'] as List<dynamic>)
      .map(
        (e) =>
            PersonalizedCalendarDayResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$PersonalizedCalendarResponseToJson(
  _PersonalizedCalendarResponse instance,
) => <String, dynamic>{'days': instance.days.map((e) => e.toJson()).toList()};

_PersonalizedCalendarDayResponse _$PersonalizedCalendarDayResponseFromJson(
  Map<String, dynamic> json,
) => _PersonalizedCalendarDayResponse(
  date: json['date'] as String,
  dayTags: (json['dayTags'] as List<dynamic>)
      .map(
        (e) => CalendarDayTagPeriodResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  personalPeriods: (json['personalPeriods'] as List<dynamic>)
      .map(
        (e) =>
            PersonalCalendarPeriodResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  transits:
      (json['transits'] as List<dynamic>?)
          ?.map(
            (e) => PersonalizedCalendarTransitResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const <PersonalizedCalendarTransitResponse>[],
);

Map<String, dynamic> _$PersonalizedCalendarDayResponseToJson(
  _PersonalizedCalendarDayResponse instance,
) => <String, dynamic>{
  'date': instance.date,
  'dayTags': instance.dayTags.map((e) => e.toJson()).toList(),
  'personalPeriods': instance.personalPeriods.map((e) => e.toJson()).toList(),
  'transits': instance.transits.map((e) => e.toJson()).toList(),
};

_CalendarDayTagPeriodResponse _$CalendarDayTagPeriodResponseFromJson(
  Map<String, dynamic> json,
) => _CalendarDayTagPeriodResponse(
  tag: $enumDecode(_$AstrologyTagEnumMap, json['tag']),
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  startAt: json['startAt'] as String,
  endAt: json['endAt'] as String,
);

Map<String, dynamic> _$CalendarDayTagPeriodResponseToJson(
  _CalendarDayTagPeriodResponse instance,
) => <String, dynamic>{
  'tag': _$AstrologyTagEnumMap[instance.tag]!,
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'startAt': instance.startAt,
  'endAt': instance.endAt,
};

const _$AstrologyTagEnumMap = {
  AstrologyTag.supportive: 'supportive',
  AstrologyTag.neutral: 'neutral',
  AstrologyTag.caution: 'caution',
};

_PersonalCalendarPeriodResponse _$PersonalCalendarPeriodResponseFromJson(
  Map<String, dynamic> json,
) => _PersonalCalendarPeriodResponse(
  tag: $enumDecode(_$AstrologyTagEnumMap, json['tag']),
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  moonSign: json['moonSign'] as String,
  nakshatra: json['nakshatra'] as String,
  nakshatraLord: json['nakshatraLord'] as String,
  lunarMansion: json['lunarMansion'] as String,
  mansionLord: json['mansionLord'] as String,
  personal: CalendarPersonalFactorsResponse.fromJson(
    json['personal'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$PersonalCalendarPeriodResponseToJson(
  _PersonalCalendarPeriodResponse instance,
) => <String, dynamic>{
  'tag': _$AstrologyTagEnumMap[instance.tag]!,
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'moonSign': instance.moonSign,
  'nakshatra': instance.nakshatra,
  'nakshatraLord': instance.nakshatraLord,
  'lunarMansion': instance.lunarMansion,
  'mansionLord': instance.mansionLord,
  'personal': instance.personal.toJson(),
};

_CalendarPersonalFactorsResponse _$CalendarPersonalFactorsResponseFromJson(
  Map<String, dynamic> json,
) => _CalendarPersonalFactorsResponse(
  taraBala: CalendarTaraBalaResponse.fromJson(
    json['taraBala'] as Map<String, dynamic>,
  ),
  chandraBala: CalendarChandraBalaResponse.fromJson(
    json['chandraBala'] as Map<String, dynamic>,
  ),
  supportive: (json['supportive'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  cautions: (json['cautions'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  explanation: json['explanation'] as String,
);

Map<String, dynamic> _$CalendarPersonalFactorsResponseToJson(
  _CalendarPersonalFactorsResponse instance,
) => <String, dynamic>{
  'taraBala': instance.taraBala.toJson(),
  'chandraBala': instance.chandraBala.toJson(),
  'supportive': instance.supportive,
  'cautions': instance.cautions,
  'explanation': instance.explanation,
};

_CalendarTaraBalaResponse _$CalendarTaraBalaResponseFromJson(
  Map<String, dynamic> json,
) => _CalendarTaraBalaResponse(
  taraName: json['taraName'] as String,
  nature: $enumDecode(_$TaraNatureEnumMap, json['nature']),
);

Map<String, dynamic> _$CalendarTaraBalaResponseToJson(
  _CalendarTaraBalaResponse instance,
) => <String, dynamic>{
  'taraName': instance.taraName,
  'nature': _$TaraNatureEnumMap[instance.nature]!,
};

const _$TaraNatureEnumMap = {
  TaraNature.favorable: 'favorable',
  TaraNature.unfavorable: 'unfavorable',
  TaraNature.neutral: 'neutral',
};

_CalendarChandraBalaResponse _$CalendarChandraBalaResponseFromJson(
  Map<String, dynamic> json,
) => _CalendarChandraBalaResponse(
  houseFromNatalMoon: (json['houseFromNatalMoon'] as num).toInt(),
  favorable: json['favorable'] as bool,
);

Map<String, dynamic> _$CalendarChandraBalaResponseToJson(
  _CalendarChandraBalaResponse instance,
) => <String, dynamic>{
  'houseFromNatalMoon': instance.houseFromNatalMoon,
  'favorable': instance.favorable,
};
