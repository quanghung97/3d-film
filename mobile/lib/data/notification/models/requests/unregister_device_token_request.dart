import 'package:freezed_annotation/freezed_annotation.dart';

part 'unregister_device_token_request.freezed.dart';
part 'unregister_device_token_request.g.dart';

/// Request body for `DELETE /notifications/device-tokens`.
@freezed
abstract class UnregisterDeviceTokenRequest
    with _$UnregisterDeviceTokenRequest {
  const factory UnregisterDeviceTokenRequest({
    /// The FCM registration token to stop delivering to, sent under the
    /// `token` wire key. Scoped to the authenticated user server-side, so it
    /// can only remove a token the caller owns.
    required String token,
  }) = _UnregisterDeviceTokenRequest;

  factory UnregisterDeviceTokenRequest.fromJson(Map<String, dynamic> json) =>
      _$UnregisterDeviceTokenRequestFromJson(json);
}
