/// Native social sign-in abstraction.
///
/// Yields a provider id token the backend can verify via
/// `IAuthRepository.loginWithSocial`.
library;

/// Provider identifiers passed to social sign-in.
abstract final class SocialAuthProvider {
  static const google = 'google';
  static const apple = 'apple';
  static const facebook = 'facebook';
}

/// Returns a provider id token for backend verification.
abstract interface class ISocialAuthService {
  /// Runs the native sign-in for [provider] and returns its id token.
  Future<String> getIdToken(String provider);
}
