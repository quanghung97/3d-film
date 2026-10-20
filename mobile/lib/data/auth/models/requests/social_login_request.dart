import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';

part 'social_login_request.freezed.dart';
part 'social_login_request.g.dart';

/// Request body for `POST /auth/social`.
@Freezed(toStringOverride: false)
abstract class SocialLoginRequest with _$SocialLoginRequest {
  const SocialLoginRequest._();

  const factory SocialLoginRequest({
    /// Identity provider that issued [idToken], serialized as its exact wire
    /// value (`apple`, `google`, or `facebook`).
    required SocialAuthProvider provider,

    /// Identity token issued by the provider, encoded as `id_token`.
    @JsonKey(name: 'id_token') required String idToken,

    /// Preferred language code for this session.
    required String language,

    /// Optional IANA timezone of the client; null when unavailable.
    String? timezone,

    /// Persistent per-installation UUID, sent as `installationId` when set.
    @JsonKey(includeIfNull: false) String? installationId,

    /// One-time provider authorization code (Google `serverAuthCode`, Apple
    /// `authorizationCode`). The backend exchanges it server-side for a
    /// provider refresh token so this sign-in's grant can later be revoked.
    /// Optional; omitted from the request body entirely when the provider
    /// SDK did not return one.
    @JsonKey(name: 'authorization_code', includeIfNull: false)
    String? authorizationCode,

    /// Display name captured during native sign-in, sent only as a fallback
    /// for a provider that withholds the name from its verified token. Apple
    /// exposes `givenName`/`familyName` on the FIRST authorization only, so
    /// without this the backend has no name to store for an Apple account.
    /// Omitted from the body entirely when absent: the backend validates with
    /// `forbidNonWhitelisted`, so an explicit null would be rejected.
    @JsonKey(name: 'full_name', includeIfNull: false) String? fullName,

    /// Explicit consent to cancel pending deletion; absent on ordinary sign-in.
    @JsonKey(name: 'reactivate_account', includeIfNull: false)
    bool? reactivateAccount,
  }) = _SocialLoginRequest;

  factory SocialLoginRequest.fromJson(Map<String, dynamic> json) =>
      _$SocialLoginRequestFromJson(json);

  @override
  String toString() =>
      'SocialLoginRequest(provider: $provider, idToken: <redacted>, '
      'language: $language, timezone: $timezone, '
      'installationId: $installationId, authorizationCode: <redacted>, '
      'fullName: $fullName)';

  /// Builds the wire request from a verified native-provider result.
  ///
  /// [language] defaults to `en` only for callers without a resolved locale;
  /// normal sign-in flows pass the current app language explicitly.
  factory SocialLoginRequest.fromEntity({
    required SocialAuthProvider provider,
    required String idToken,
    String language = 'en',
    String? timezone,
    String? installationId,
    String? authorizationCode,
    String? fullName,
    bool? reactivateAccount,
  }) => SocialLoginRequest(
    provider: provider,
    idToken: idToken,
    language: language,
    timezone: timezone,
    installationId: installationId,
    authorizationCode: authorizationCode,
    fullName: fullName,
    reactivateAccount: reactivateAccount,
  );
}
