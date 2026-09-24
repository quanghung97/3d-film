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
  leaseId: json['leaseId'] as String?,
  unlockedUntil: json['unlockedUntil'] == null
      ? null
      : DateTime.parse(json['unlockedUntil'] as String),
  lockedUntil: json['lockedUntil'] == null
      ? null
      : DateTime.parse(json['lockedUntil'] as String),
);

Map<String, dynamic> _$JournalPinStatusResponseToJson(
  _JournalPinStatusResponse instance,
) => <String, dynamic>{
  'set': instance.set,
  'unlocked': instance.unlocked,
  'leaseId': instance.leaseId,
  'unlockedUntil': instance.unlockedUntil?.toIso8601String(),
  'lockedUntil': instance.lockedUntil?.toIso8601String(),
};
