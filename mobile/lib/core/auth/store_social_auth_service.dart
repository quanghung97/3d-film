import 'dart:convert';
import 'dart:math';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/config/app_config.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Real [ISocialAuthService] backed by the native social sign-in SDKs.
///
/// Each provider returns a token the backend `/api/v1/auth/social` endpoint
/// verifies: Google and Apple yield a real OIDC id token; Facebook's SDK
/// exposes only an access token, so it is forwarded as the token (the
/// backend distinguishes by provider). Native config (OAuth client ids,
/// Apple capability, Facebook app id) is required for these to succeed at
/// runtime — see the bootstrap script's follow-up notes.
///
/// Google and Apple also yield a one-time authorization code alongside the
/// id token (Facebook is out of scope for this — see
/// [_facebookSignIn]). Capturing it is best-effort: sign-in must still
/// succeed when it is unavailable.
class StoreSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(String provider) async {
    switch (provider) {
      case SocialAuthProvider.google:
        return _googleSignIn();
      case SocialAuthProvider.apple:
        return _appleSignIn();
      case SocialAuthProvider.facebook:
        return _facebookSignIn();
      default:
        throw ArgumentError.value(provider, 'provider', 'Unsupported provider');
    }
  }

  Future<SocialSignInResult> _googleSignIn() async {
    // google_sign_in 7.x: initialize the singleton, then authenticate; the id
    // token comes off the account's authentication tokens. Pass the Web
    // client id as serverClientId so the issued id token's `aud` matches the
    // backend's expected client id, not the platform's native client id.
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleServerClientId,
    );
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google sign-in returned no id token');
    }
    return SocialSignInResult(
      idToken: idToken,
      authorizationCode: await _googleServerAuthCode(account),
    );
  }

  // Requests the one-time server auth code for the already-granted scopes.
  // Optional: some accounts/devices never return one, and sign-in must still
  // succeed without it — it only disables later server-side revocation of
  // this grant.
  Future<String?> _googleServerAuthCode(GoogleSignInAccount account) async {
    try {
      final serverAuth = await account.authorizationClient.authorizeServer(
        const <String>[],
      );
      return serverAuth?.serverAuthCode;
    } on GoogleSignInException {
      return null;
    }
  }

  Future<SocialSignInResult> _appleSignIn() async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: _sha256(_generateNonce()),
    );
    final identityToken = credential.identityToken;
    if (identityToken == null) {
      throw StateError('Apple sign-in returned no identity token');
    }
    return SocialSignInResult(
      idToken: identityToken,
      authorizationCode: credential.authorizationCode,
      fullName: _appleFullName(credential),
    );
  }

  // Apple puts the name on the credential and ONLY on the first authorization
  // — never inside the identity token. Capturing it here is the single chance
  // to learn it; every later sign-in returns null and the backend keeps the
  // name it already stored.
  String? _appleFullName(AuthorizationCredentialAppleID credential) {
    final parts = [
      credential.givenName,
      credential.familyName,
    ].whereType<String>().map((part) => part.trim()).where((p) => p.isNotEmpty);
    return parts.isEmpty ? null : parts.join(' ');
  }

  Future<SocialSignInResult> _facebookSignIn() async {
    final isTrackingAuthorized = await _requestTrackingPermission();
    final result = await FacebookAuth.instance.login(
      // `email` is required for Facebook to return one at all: the backend
      // asks Graph for the email field and reads the `email` claim from the
      // Limited Login token, but without this grant both come back empty and
      // the account is created with no email.
      permissions: ['public_profile', 'email'],
      // Classic Login is only permitted once ATT is authorized. Without
      // consent iOS requires Limited Login, which returns an OIDC token the
      // backend verifies through its JWKS path instead.
      loginTracking: isTrackingAuthorized
          ? LoginTracking.enabled
          : LoginTracking.limited,
    );
    final token = result.accessToken;
    if (result.status != LoginStatus.success || token == null) {
      throw StateError('Facebook login failed: ${result.status.name}');
    }
    // Classic Login yields an access token and Limited Login an OIDC JWT; the
    // backend detects which by trying to decode a JWT header. Facebook is out
    // of scope for revocation, so no authorization code is captured, and it
    // carries the name in the token itself, so no fullName fallback is sent.
    return SocialSignInResult(idToken: token.tokenString);
  }

  // ATT must be requested before Facebook login on iOS 14.5+, and its answer
  // selects Classic vs Limited Login above. The ATT modal needs 600ms to fully
  // dismiss before the Facebook modal opens —
  // otherwise iOS treats opening it as an immediate cancel of the ATT prompt
  // and FBSDK reports a false "user cancelled" login.
  Future<bool> _requestTrackingPermission() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return true;
    final current = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (current != TrackingStatus.notDetermined) {
      return current == TrackingStatus.authorized;
    }
    final status = await AppTrackingTransparency.requestTrackingAuthorization();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return status == TrackingStatus.authorized;
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256(String input) => sha256.convert(utf8.encode(input)).toString();
}
