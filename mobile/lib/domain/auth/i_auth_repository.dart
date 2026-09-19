import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/linked_provider_entity.dart';

/// Social login + token lifecycle. Methods throw `ApiException` on failure;
/// they never return null to signal an error.
abstract interface class IAuthRepository {
  /// Verify a provider id token server-side and start a session.
  ///
  /// [authorizationCode] is the optional one-time provider authorization
  /// code (Google `serverAuthCode`, Apple `authorizationCode`); the backend
  /// exchanges it for a provider refresh token so the grant can later be
  /// revoked. Sign-in still succeeds when it is omitted.
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
  });

  /// Attach another social provider to the account that is already signed in.
  ///
  /// [authorizationCode] serves the same purpose as in [loginWithSocial]:
  /// without it the newly linked Apple identity cannot be revoked when the
  /// account is deleted. Linking still succeeds when it is omitted.
  ///
  /// Idempotent — relinking an identity the account already owns returns
  /// `alreadyLinked: true` rather than throwing.
  Future<LinkedProviderEntity> linkProvider({
    required String provider,
    required String idToken,
    String? authorizationCode,
  });

  /// Detach a social provider from the signed-in account.
  ///
  /// Throws `ApiException` (AUTH-008) when it is the last remaining sign-in
  /// method — removing it would lock the user out of their own account.
  Future<void> unlinkProvider(String provider);

  /// Ask the backend to acknowledge logout for the current session.
  ///
  /// The app-scoped [AuthBloc] clears the persisted token pair regardless of
  /// whether this remote request succeeds.
  Future<void> logout();
}
