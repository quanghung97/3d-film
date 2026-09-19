import 'package:freezed_annotation/freezed_annotation.dart';

part 'social_login_request.freezed.dart';
part 'social_login_request.g.dart';

/// Request body for `POST /auth/social`.
@Freezed(toJson: true, fromJson: false)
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
  }) = _SocialLoginRequest;

  factory SocialLoginRequest.fromEntity({
    required String provider,
    required String idToken,
    String language = 'en',
    String? timezone,
    String? authorizationCode,
  }) => SocialLoginRequest(
    provider: provider,
    idToken: idToken,
    language: language,
    timezone: timezone,
    authorizationCode: authorizationCode,
  );
}
