/// Credential operations bound to the local session that initiated them.
abstract interface class AuthSessionTokens {
  int get sessionRevision;

  Future<String> readAccessToken();
  Future<String> readRefreshToken();

  /// Rotates credentials only while [expectedRevision] still owns the session.
  Future<bool> rotateTokens({
    required int expectedRevision,
    required String accessToken,
    required String refreshToken,
  });

  /// Removes credentials only while [expectedRevision] still owns the session.
  Future<bool> clearTokens({required int expectedRevision});
}
