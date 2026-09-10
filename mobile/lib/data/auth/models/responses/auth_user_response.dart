import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'auth_user_response.freezed.dart';
part 'auth_user_response.g.dart';

/// `user` payload returned by the backend auth endpoints.
@Freezed(fromJson: true, toJson: false)
abstract class AuthUserResponse with _$AuthUserResponse {
  const factory AuthUserResponse({
    /// Stable user identifier assigned by the backend.
    @JsonKey(name: 'user_id') required String userId,

    /// True when this social-auth request created the user account.
    @JsonKey(name: 'is_new_user') required bool isNewUser,

    /// True after the user has completed the onboarding flow.
    @JsonKey(name: 'has_completed_onboarding')
    required bool hasCompletedOnboarding,

    /// Preferred language stored for the user.
    required String language,

    /// User-facing display name, when the provider/account has one.
    String? name,

    /// Profile image URL, when the provider/account has one.
    @JsonKey(name: 'avatar_url') String? avatarUrl,

    /// Entry mode selected during onboarding (`journal` or `life_map`).
    /// Null means the user has not selected an access mode yet.
    @JsonKey(name: 'access_mode') String? accessMode,
  }) = _AuthUserResponse;

  factory AuthUserResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthUserResponseFromJson(json);
}

extension AuthUserResponseMapping on AuthUserResponse {
  /// Maps the backend user snapshot to the domain user.
  ///
  /// The `/auth/social` response does not include an email field, so
  /// [UserEntity.email] remains null for this flow.
  UserEntity toEntity() => UserEntity(
    id: userId,
    isNewUser: isNewUser,
    hasCompletedOnboarding: hasCompletedOnboarding,
    language: language,
    accessMode: accessMode,
    name: name,
    avatarUrl: avatarUrl,
  );
}
