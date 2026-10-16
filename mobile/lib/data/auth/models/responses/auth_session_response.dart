import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/auth/models/responses/entitlement_response.dart';
import 'package:lifelight/data/onboarding/models/responses/onboarding_signature_response.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';

part 'auth_session_response.freezed.dart';
part 'auth_session_response.g.dart';

/// Response envelope returned by auth token endpoints and final consent.
@Freezed(fromJson: true, toJson: false, toStringOverride: false)
abstract class AuthSessionResponse with _$AuthSessionResponse {
  const AuthSessionResponse._();

  const factory AuthSessionResponse({
    /// Short-lived JWT used in the `Authorization: Bearer` header.
    @JsonKey(name: 'access_token') required String accessToken,

    /// Long-lived token used to obtain a new access-token pair.
    @JsonKey(name: 'refresh_token') required String refreshToken,

    /// Authentication scheme returned by the backend; currently `Bearer`.
    @JsonKey(name: 'token_type') required String tokenType,

    /// Access-token lifetime in seconds.
    @JsonKey(name: 'expires_in') required int expiresIn,

    /// User snapshot associated with the issued token pair.
    required AuthUserResponse user,

    /// Entitlement and interpretation-preference snapshot for the user.
    required EntitlementResponse entitlement,

    /// Transient onboarding readings; present only on final consent and
    /// absent (empty) for login and refresh.
    @Default(<OnboardingSignatureResponse>[])
    List<OnboardingSignatureResponse> signatures,
  }) = _AuthSessionResponse;

  factory AuthSessionResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionResponseFromJson(json);

  @override
  String toString() =>
      'AuthSessionResponse(accessToken: <redacted>, '
      'refreshToken: <redacted>, tokenType: $tokenType, '
      'expiresIn: $expiresIn, user: $user, entitlement: $entitlement)';

  /// Maps the wire response into the domain session used by mobile.
  ///
  /// Credentials and transport metadata remain data-layer-only.
  AuthSessionEntity toEntity() => AuthSessionEntity(
    user: user.toEntity(),
    entitlement: entitlement.toEntity(),
  );
}
