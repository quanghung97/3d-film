// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_keepalive_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalKeepaliveResponse _$JournalKeepaliveResponseFromJson(
  Map<String, dynamic> json,
) => _JournalKeepaliveResponse(
  unlockedUntil: DateTime.parse(json['unlockedUntil'] as String),
);

Map<String, dynamic> _$JournalKeepaliveResponseToJson(
  _JournalKeepaliveResponse instance,
) => <String, dynamic>{
  'unlockedUntil': instance.unlockedUntil.toIso8601String(),
};
