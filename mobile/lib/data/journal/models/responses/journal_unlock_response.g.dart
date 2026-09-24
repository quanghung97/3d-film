// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_unlock_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalUnlockResponse _$JournalUnlockResponseFromJson(
  Map<String, dynamic> json,
) => _JournalUnlockResponse(
  unlocked: json['unlocked'] as bool,
  leaseId: json['leaseId'] as String?,
);

Map<String, dynamic> _$JournalUnlockResponseToJson(
  _JournalUnlockResponse instance,
) => <String, dynamic>{
  'unlocked': instance.unlocked,
  'leaseId': instance.leaseId,
};
