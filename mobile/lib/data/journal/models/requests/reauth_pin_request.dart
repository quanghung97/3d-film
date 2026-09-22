import 'package:freezed_annotation/freezed_annotation.dart';

part 'reauth_pin_request.freezed.dart';
part 'reauth_pin_request.g.dart';

@freezed
abstract class ReauthPinRequest with _$ReauthPinRequest {
  const factory ReauthPinRequest({
    /// Identity provider: apple, google, or facebook.
    required String provider,

    /// Fresh provider credential, sent as `id_token`.
    @JsonKey(name: 'id_token') required String idToken,
  }) = _ReauthPinRequest;

  factory ReauthPinRequest.fromJson(Map<String, dynamic> json) =>
      _$ReauthPinRequestFromJson(json);
}
