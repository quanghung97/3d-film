// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_pin_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ResetPinRequest _$ResetPinRequestFromJson(Map<String, dynamic> json) =>
    _ResetPinRequest(
      pin: json['pin'] as String,
      confirmPin: json['confirmPin'] as String,
    );

Map<String, dynamic> _$ResetPinRequestToJson(_ResetPinRequest instance) =>
    <String, dynamic>{'pin': instance.pin, 'confirmPin': instance.confirmPin};
