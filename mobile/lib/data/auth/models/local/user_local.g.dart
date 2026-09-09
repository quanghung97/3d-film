// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_local.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserLocal _$UserLocalFromJson(Map<String, dynamic> json) => UserLocal(
  id: json['id'] as String,
  email: json['email'] as String?,
  name: json['name'] as String?,
  avatarUrl: json['avatar_url'] as String?,
);

Map<String, dynamic> _$UserLocalToJson(UserLocal instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'name': instance.name,
  'avatar_url': instance.avatarUrl,
};
