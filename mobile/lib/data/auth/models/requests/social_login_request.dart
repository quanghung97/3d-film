import 'package:freezed_annotation/freezed_annotation.dart';

part 'social_login_request.freezed.dart';
part 'social_login_request.g.dart';

/// Request body for the placeholder login endpoint.
///
/// TODO(replace-api): the real `/auth/social` contract takes `provider` +
/// `idToken` directly and verifies the token server-side. The placeholder
/// backend (dummyjson.com) only understands username/password, so
/// [SocialLoginRequest.fromEntity] maps a social sign-in onto its fixed demo
/// credentials — the provider/idToken are carried here for shape parity but
/// are not sent over the wire until the real contract lands.
@Freezed(toJson: true, fromJson: false)
abstract class SocialLoginRequest with _$SocialLoginRequest {
  const factory SocialLoginRequest({
    required String username,
    required String password,
    @JsonKey(name: 'expiresInMins') @Default(60) int expiresInMinutes,
  }) = _SocialLoginRequest;

  /// TODO(replace-api): swap this mapping for the real `/auth/social`
  /// contract (`{provider, idToken}`) once the backend exists.
  factory SocialLoginRequest.fromEntity({
    required String provider,
    required String idToken,
  }) => const SocialLoginRequest(username: 'emilys', password: 'emilyspass');
}
