/// Native social sign-in abstraction.
///
/// Yields a provider id token the backend can verify via
/// `IAuthRepository.loginWithSocial`, plus an optional authorization code
/// the backend can exchange server-side for a provider refresh token.
library;

/// Provider identifiers passed to social sign-in.
abstract final class SocialAuthProvider {
  static const google = 'google';
  static const apple = 'apple';
  static const facebook = 'facebook';
}

/// Outcome of a native social sign-in.
class SocialSignInResult {
  const SocialSignInResult({
    required this.idToken,
    this.authorizationCode,
    this.fullName,
  });

  /// Provider id token the backend verifies via `loginWithSocial`.
  final String idToken;

  /// One-time provider authorization code (Google `serverAuthCode`, Apple
  /// `authorizationCode`) the backend exchanges for a provider refresh token
  /// so this grant can later be revoked. Not every sign-in returns one —
  /// Facebook never does — and callers must still complete sign-in when it
  /// is absent.
  final String? authorizationCode;

  /// Display name the native SDK exposed alongside the credential, when the
  /// provider does not carry it inside the verified token.
  ///
  /// Apple returns `givenName`/`familyName` on the FIRST authorization only
  /// and never inside the identity token, so this is the sole opportunity to
  /// capture an Apple user's name. Google and Facebook put the name in the
  /// token the backend already verifies, so they leave this null.
  final String? fullName;
}

/// Runs native sign-in and returns its tokens for backend verification.
abstract interface class ISocialAuthService {
  /// Runs the native sign-in for [provider].
  Future<SocialSignInResult> signIn(String provider);
}
