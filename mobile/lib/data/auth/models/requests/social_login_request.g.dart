// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_login_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SocialLoginRequest _$SocialLoginRequestFromJson(Map<String, dynamic> json) =>
    _SocialLoginRequest(
      provider: $enumDecode(_$SocialAuthProviderEnumMap, json['provider']),
      idToken: json['id_token'] as String,
      language: json['language'] as String,
      timezone: json['timezone'] as String?,
      installationId: json['installationId'] as String?,
      authorizationCode: json['authorization_code'] as String?,
      fullName: json['full_name'] as String?,
      reactivateAccount: json['reactivate_account'] as bool?,
    );

Map<String, dynamic> _$SocialLoginRequestToJson(_SocialLoginRequest instance) =>
    <String, dynamic>{
      'provider': _$SocialAuthProviderEnumMap[instance.provider]!,
      'id_token': instance.idToken,
      'language': instance.language,
      'timezone': instance.timezone,
      'installationId': ?instance.installationId,
      'authorization_code': ?instance.authorizationCode,
      'full_name': ?instance.fullName,
      'reactivate_account': ?instance.reactivateAccount,
    };

const _$SocialAuthProviderEnumMap = {
  SocialAuthProvider.apple: 'apple',
  SocialAuthProvider.google: 'google',
  SocialAuthProvider.facebook: 'facebook',
};
