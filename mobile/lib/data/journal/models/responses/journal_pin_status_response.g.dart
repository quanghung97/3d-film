// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_pin_status_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalPinStatusResponse _$JournalPinStatusResponseFromJson(
  Map<String, dynamic> json,
) => _JournalPinStatusResponse(
  set: json['set'] as bool,
  unlocked: json['unlocked'] as bool,
  lockedUntil: json['lockedUntil'] == null
      ? null
      : DateTime.parse(json['lockedUntil'] as String),
);

Map<String, dynamic> _$JournalPinStatusResponseToJson(
  _JournalPinStatusResponse instance,
) => <String, dynamic>{
  'set': instance.set,
  'unlocked': instance.unlocked,
  'lockedUntil': instance.lockedUntil?.toIso8601String(),
};
