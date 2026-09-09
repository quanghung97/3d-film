import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';

/// Pure-domain user, independent of any API/wire shape.
@freezed
abstract class UserEntity with _$UserEntity {
  const factory UserEntity({
    /// Stable user identifier assigned by the backend.
    required String id,

    /// Whether the social-login exchange created a new account.
    required bool isNewUser,

    /// Whether the user has completed the onboarding flow.
    required bool hasCompletedOnboarding,

    /// Preferred language stored for the user.
    required String language,

    /// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
    String? accessMode,

    /// Optional contact email when the current domain source provides one.
    String? email,

    /// User-facing display name.
    String? name,

    /// URL of the user's profile image, when available.
    String? avatarUrl,
  }) = _UserEntity;
}
