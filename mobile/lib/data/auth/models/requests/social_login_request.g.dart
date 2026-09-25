// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_login_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SocialLoginRequest _$SocialLoginRequestFromJson(Map<String, dynamic> json) =>
    _SocialLoginRequest(
      provider: json['provider'] as String,
      idToken: json['id_token'] as String,
      language: json['language'] as String,
      timezone: json['timezone'] as String?,
      installationId: json['installationId'] as String?,
      authorizationCode: json['authorization_code'] as String?,
      fullName: json['full_name'] as String?,
    );

Map<String, dynamic> _$SocialLoginRequestToJson(_SocialLoginRequest instance) =>
    <String, dynamic>{
      'provider': instance.provider,
      'id_token': instance.idToken,
      'language': instance.language,
      'timezone': instance.timezone,
      'installationId': ?instance.installationId,
      'authorization_code': ?instance.authorizationCode,
      'full_name': ?instance.fullName,
    };
