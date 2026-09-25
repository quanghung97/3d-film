// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_journal_entry_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateJournalEntryRequest _$CreateJournalEntryRequestFromJson(
  Map<String, dynamic> json,
) => _CreateJournalEntryRequest(
  body: json['body'] as String,
  title: json['title'] as String?,
);

Map<String, dynamic> _$CreateJournalEntryRequestToJson(
  _CreateJournalEntryRequest instance,
) => <String, dynamic>{'body': instance.body, 'title': ?instance.title};
