// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_calendar_day_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalCalendarDayResponse _$JournalCalendarDayResponseFromJson(
  Map<String, dynamic> json,
) => _JournalCalendarDayResponse(
  day: json['day'] as String,
  hasJournal: json['hasJournal'] as bool,
  hasEvent: json['hasEvent'] as bool? ?? false,
);

Map<String, dynamic> _$JournalCalendarDayResponseToJson(
  _JournalCalendarDayResponse instance,
) => <String, dynamic>{
  'day': instance.day,
  'hasJournal': instance.hasJournal,
  'hasEvent': instance.hasEvent,
};
