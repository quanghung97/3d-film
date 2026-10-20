import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Social login + token lifecycle. Methods throw `AppFailure` on failure;
/// they never return null to signal an error.
abstract interface class IAuthRepository {
  /// Verify a provider id token server-side and start a session.
  ///
  /// [authorizationCode] is the optional one-time provider authorization
  /// code (Google `serverAuthCode`, Apple `authorizationCode`); the backend
  /// exchanges it for a provider refresh token so the grant can later be
  /// revoked. Sign-in still succeeds when it is omitted.
  ///
  /// [fullName] is the display name captured during native sign-in, forwarded
  /// only as a fallback for a provider that withholds the name from its
  /// verified token (Apple supplies it on the first authorization only). The
  /// backend prefers the provider-attested name whenever it has one.
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  });

  /// Ask the backend to acknowledge logout for the current session.
  ///
  /// The app-scoped [AuthBloc] clears the persisted token pair regardless of
  /// whether this remote request succeeds.
  Future<void> logout();
}
