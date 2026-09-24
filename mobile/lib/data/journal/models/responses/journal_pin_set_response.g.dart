// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_pin_set_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalPinSetResponse _$JournalPinSetResponseFromJson(
  Map<String, dynamic> json,
) => _JournalPinSetResponse(
  set: json['set'] as bool,
  leaseId: json['leaseId'] as String?,
);

Map<String, dynamic> _$JournalPinSetResponseToJson(
  _JournalPinSetResponse instance,
) => <String, dynamic>{'set': instance.set, 'leaseId': instance.leaseId};
