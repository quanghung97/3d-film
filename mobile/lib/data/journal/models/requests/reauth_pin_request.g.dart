// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reauth_pin_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReauthPinRequest _$ReauthPinRequestFromJson(Map<String, dynamic> json) =>
    _ReauthPinRequest(
      provider: json['provider'] as String,
      idToken: json['id_token'] as String,
    );

Map<String, dynamic> _$ReauthPinRequestToJson(_ReauthPinRequest instance) =>
    <String, dynamic>{
      'provider': instance.provider,
      'id_token': instance.idToken,
    };
