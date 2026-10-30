// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reauth_pin_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReauthPinRequest _$ReauthPinRequestFromJson(Map<String, dynamic> json) =>
    _ReauthPinRequest(
      provider: $enumDecode(_$SocialAuthProviderEnumMap, json['provider']),
      idToken: json['id_token'] as String,
    );

Map<String, dynamic> _$ReauthPinRequestToJson(_ReauthPinRequest instance) =>
    <String, dynamic>{
      'provider': _$SocialAuthProviderEnumMap[instance.provider]!,
      'id_token': instance.idToken,
    };

const _$SocialAuthProviderEnumMap = {
  SocialAuthProvider.apple: 'apple',
  SocialAuthProvider.google: 'google',
  SocialAuthProvider.facebook: 'facebook',
};
