import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_provider_response.freezed.dart';
part 'link_provider_response.g.dart';

/// Result of `POST /auth/link`.
@freezed
abstract class LinkProviderResponse with _$LinkProviderResponse {
  const factory LinkProviderResponse({
    /// The provider that is now attached: `apple`, `google`, or `facebook`.
    required String provider,

    /// The provider's stable subject for this user. Together with [provider]
    /// this is the identity the backend treats as the source of truth for
    /// "same account" — never the email.
    @JsonKey(name: 'provider_user_id') required String providerUserId,

    /// True when this exact identity was already attached, so the call changed
    /// nothing. Not an error: linking is idempotent.
    @JsonKey(name: 'already_linked') required bool alreadyLinked,
  }) = _LinkProviderResponse;

  factory LinkProviderResponse.fromJson(Map<String, dynamic> json) =>
      _$LinkProviderResponseFromJson(json);
}
