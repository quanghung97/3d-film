import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/auth/models/responses/entitlement_response.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';

part 'auth_session_response.freezed.dart';
part 'auth_session_response.g.dart';

/// Response envelope returned by `POST /auth/social` and `POST /auth/refresh`.
@Freezed(fromJson: true, toJson: false)
abstract class AuthSessionResponse with _$AuthSessionResponse {
  const AuthSessionResponse._();

  const factory AuthSessionResponse({
    @JsonKey(name: 'access_token') required String accessToken,
    @JsonKey(name: 'refresh_token') required String refreshToken,
    @JsonKey(name: 'token_type') required String tokenType,
    @JsonKey(name: 'expires_in') required int expiresIn,
    required AuthUserResponse user,
    required EntitlementResponse entitlement,
  }) = _AuthSessionResponse;

  factory AuthSessionResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionResponseFromJson(json);

  AuthSessionEntity toEntity() => AuthSessionEntity(
    accessToken: accessToken,
    refreshToken: refreshToken,
    user: user.toEntity(),
    isNewUser: user.isNewUser,
    hasCompletedOnboarding: user.hasCompletedOnboarding,
    language: user.language,
    accessMode: user.accessMode,
    entitlement: entitlement.toEntity(),
  );
}
