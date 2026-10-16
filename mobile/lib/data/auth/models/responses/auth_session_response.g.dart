// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthSessionResponse _$AuthSessionResponseFromJson(Map<String, dynamic> json) =>
    _AuthSessionResponse(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: json['token_type'] as String,
      expiresIn: (json['expires_in'] as num).toInt(),
      user: AuthUserResponse.fromJson(json['user'] as Map<String, dynamic>),
      entitlement: EntitlementResponse.fromJson(
        json['entitlement'] as Map<String, dynamic>,
      ),
      signatures:
          (json['signatures'] as List<dynamic>?)
              ?.map(
                (e) => OnboardingSignatureResponse.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const <OnboardingSignatureResponse>[],
    );
