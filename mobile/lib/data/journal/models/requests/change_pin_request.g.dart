// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_pin_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChangePinRequest _$ChangePinRequestFromJson(Map<String, dynamic> json) =>
    _ChangePinRequest(
      currentPin: json['currentPin'] as String,
      newPin: json['newPin'] as String,
      confirmNewPin: json['confirmNewPin'] as String,
    );

Map<String, dynamic> _$ChangePinRequestToJson(_ChangePinRequest instance) =>
    <String, dynamic>{
      'currentPin': instance.currentPin,
      'newPin': instance.newPin,
      'confirmNewPin': instance.confirmNewPin,
    };
