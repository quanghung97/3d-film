import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Social login + token lifecycle. Methods throw `ApiException` on failure;
/// they never return null to signal an error.
abstract interface class IAuthRepository {
  /// Verify a provider id token server-side and start a session.
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
  });

  /// Fetch the current user for the stored session.
  Future<UserEntity> getCurrentUser();

  /// Clear the persisted session locally.
  Future<void> logout();
}
