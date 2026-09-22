import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/access_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'auth_session_entity.freezed.dart';

/// Pure-domain auth session returned by social login / refresh.
@freezed
abstract class AuthSessionEntity with _$AuthSessionEntity {
  const factory AuthSessionEntity({
    /// Short-lived JWT used in the `Authorization: Bearer` header.
    required String accessToken,

    /// Long-lived token used to obtain a new access-token pair.
    required String refreshToken,

    /// Domain user associated with the authenticated session.
    required UserEntity user,

    /// Whether this auth exchange created a new account; refresh responses
    /// always set this to false.
    required bool isNewUser,

    /// Whether the user has completed the onboarding flow.
    required bool hasCompletedOnboarding,

    /// Preferred language returned for the authenticated user.
    required String language,

    /// Current subscription tier and interpretation preferences.
    required EntitlementEntity entitlement,

    /// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
    AccessMode? accessMode,
  }) = _AuthSessionEntity;
}
