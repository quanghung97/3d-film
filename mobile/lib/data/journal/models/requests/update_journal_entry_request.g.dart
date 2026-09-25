// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_journal_entry_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateJournalEntryRequest _$UpdateJournalEntryRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateJournalEntryRequest(
  body: json['body'] as String,
  title: json['title'] as String?,
);

Map<String, dynamic> _$UpdateJournalEntryRequestToJson(
  _UpdateJournalEntryRequest instance,
) => <String, dynamic>{'body': instance.body, 'title': instance.title};
