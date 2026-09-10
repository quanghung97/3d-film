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
  isNewUser: json['is_new_user'] as bool? ?? false,
  hasCompletedOnboarding: json['has_completed_onboarding'] as bool? ?? false,
  language: json['language'] as String? ?? 'en',
  accessMode: json['access_mode'] as String?,
);

Map<String, dynamic> _$UserLocalToJson(UserLocal instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'name': instance.name,
  'avatar_url': instance.avatarUrl,
  'is_new_user': instance.isNewUser,
  'has_completed_onboarding': instance.hasCompletedOnboarding,
  'language': instance.language,
  'access_mode': instance.accessMode,
};
