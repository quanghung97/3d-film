// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_pin_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SetPinRequest _$SetPinRequestFromJson(Map<String, dynamic> json) =>
    _SetPinRequest(
      pin: json['pin'] as String,
      confirmPin: json['confirmPin'] as String,
    );

Map<String, dynamic> _$SetPinRequestToJson(_SetPinRequest instance) =>
    <String, dynamic>{'pin': instance.pin, 'confirmPin': instance.confirmPin};
