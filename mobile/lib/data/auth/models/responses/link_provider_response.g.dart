// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_provider_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LinkProviderResponse _$LinkProviderResponseFromJson(
  Map<String, dynamic> json,
) => _LinkProviderResponse(
  provider: json['provider'] as String,
  providerUserId: json['provider_user_id'] as String,
  alreadyLinked: json['already_linked'] as bool,
);

Map<String, dynamic> _$LinkProviderResponseToJson(
  _LinkProviderResponse instance,
) => <String, dynamic>{
  'provider': instance.provider,
  'provider_user_id': instance.providerUserId,
  'already_linked': instance.alreadyLinked,
};
