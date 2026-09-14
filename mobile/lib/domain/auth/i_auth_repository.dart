import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';

/// Social login + token lifecycle. Methods throw `ApiException` on failure;
/// they never return null to signal an error.
abstract interface class IAuthRepository {
  /// Verify a provider id token server-side and start a session.
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
  });

  /// Ask the backend to acknowledge logout for the current session.
  ///
  /// The app-scoped [AuthBloc] clears the persisted token pair regardless of
  /// whether this remote request succeeds.
  Future<void> logout();
}
