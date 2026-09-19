// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_provider_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LinkProviderRequest _$LinkProviderRequestFromJson(Map<String, dynamic> json) =>
    _LinkProviderRequest(
      provider: json['provider'] as String,
      idToken: json['id_token'] as String,
      authorizationCode: json['authorization_code'] as String?,
    );

Map<String, dynamic> _$LinkProviderRequestToJson(
  _LinkProviderRequest instance,
) => <String, dynamic>{
  'provider': instance.provider,
  'id_token': instance.idToken,
  'authorization_code': ?instance.authorizationCode,
};
