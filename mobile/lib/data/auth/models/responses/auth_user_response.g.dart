// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthUserResponse _$AuthUserResponseFromJson(Map<String, dynamic> json) =>
    _AuthUserResponse(
      userId: json['user_id'] as String,
      isNewUser: json['is_new_user'] as bool,
      hasCompletedOnboarding: json['has_completed_onboarding'] as bool,
      language: json['language'] as String,
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      accessMode: json['access_mode'] as String?,
    );
