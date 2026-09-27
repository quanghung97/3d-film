import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

part 'auth_session_entity.freezed.dart';

/// Credential-free authenticated account snapshot.
@freezed
abstract class AuthSessionEntity with _$AuthSessionEntity {
  const factory AuthSessionEntity({
    /// Domain user associated with the authenticated session.
    required UserEntity user,

    /// Current subscription tier and interpretation preferences.
    required EntitlementEntity entitlement,
  }) = _AuthSessionEntity;
}
