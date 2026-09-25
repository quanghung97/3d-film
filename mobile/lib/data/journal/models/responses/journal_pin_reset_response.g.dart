// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_pin_reset_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalPinResetResponse _$JournalPinResetResponseFromJson(
  Map<String, dynamic> json,
) => _JournalPinResetResponse(
  reset: json['reset'] as bool,
  leaseId: json['leaseId'] as String?,
);

Map<String, dynamic> _$JournalPinResetResponseToJson(
  _JournalPinResetResponse instance,
) => <String, dynamic>{'reset': instance.reset, 'leaseId': instance.leaseId};
