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
  }) = _SocialLoginRequest;

  factory SocialLoginRequest.fromEntity({
    required String provider,
    required String idToken,
    String language = 'en',
    String? timezone,
  }) => SocialLoginRequest(
    provider: provider,
    idToken: idToken,
    language: language,
    timezone: timezone,
  );
}
