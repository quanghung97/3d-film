// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_entry_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalEntryResponse _$JournalEntryResponseFromJson(
  Map<String, dynamic> json,
) => _JournalEntryResponse(
  id: json['id'] as String,
  calendarDayId: json['calendarDayId'] as String,
  body: json['body'] as String,
  title: json['title'] as String?,
  entryTimestamp: DateTime.parse(json['entryTimestamp'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$JournalEntryResponseToJson(
  _JournalEntryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'calendarDayId': instance.calendarDayId,
  'body': instance.body,
  'title': instance.title,
  'entryTimestamp': instance.entryTimestamp.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
