import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_provider_request.freezed.dart';
part 'link_provider_request.g.dart';

/// Body for `POST /auth/link` — attach another social provider to the account
/// that is already signed in.
@freezed
abstract class LinkProviderRequest with _$LinkProviderRequest {
  const factory LinkProviderRequest({
    /// Which provider is being linked: `apple`, `google`, or `facebook`.
    required String provider,

    /// The provider `id_token`, verified server-side. Wire name stays snake_case
    /// to match the backend contract exactly.
    @JsonKey(name: 'id_token') required String idToken,

    /// One-time provider authorization code, exchanged server-side for a
    /// refresh token so this newly linked Apple grant can be revoked when the
    /// account is deleted (App Store Review Guideline 5.1.1(v)).
    ///
    /// Optional and omitted when null: a provider that returns no code must
    /// still be linkable. Without it the linked identity simply is not
    /// revocable later.
    @JsonKey(name: 'authorization_code', includeIfNull: false)
    String? authorizationCode,
  }) = _LinkProviderRequest;

  factory LinkProviderRequest.fromJson(Map<String, dynamic> json) =>
      _$LinkProviderRequestFromJson(json);
}
