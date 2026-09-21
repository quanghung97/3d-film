import 'package:freezed_annotation/freezed_annotation.dart';

part 'social_login_request.freezed.dart';
part 'social_login_request.g.dart';

/// Request body for `POST /auth/social`.
@freezed
abstract class SocialLoginRequest with _$SocialLoginRequest {
  const factory SocialLoginRequest({
    required String provider,
    @JsonKey(name: 'id_token') required String idToken,
    required String language,
    String? timezone,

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
  }) = _SocialLoginRequest;

  factory SocialLoginRequest.fromJson(Map<String, dynamic> json) =>
      _$SocialLoginRequestFromJson(json);

  factory SocialLoginRequest.fromEntity({
    required String provider,
    required String idToken,
    String language = 'en',
    String? timezone,
    String? authorizationCode,
    String? fullName,
  }) => SocialLoginRequest(
    provider: provider,
    idToken: idToken,
    language: language,
    timezone: timezone,
    authorizationCode: authorizationCode,
    fullName: fullName,
  );
}
