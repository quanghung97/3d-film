import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';

part 'register_device_token_request.freezed.dart';
part 'register_device_token_request.g.dart';

/// Request body for `POST /notifications/device-tokens`.
@freezed
abstract class RegisterDeviceTokenRequest with _$RegisterDeviceTokenRequest {
  const factory RegisterDeviceTokenRequest({
    /// The FCM registration token, sent under the `token` wire key. The server
    /// treats it as the unique identity of the device, reassigning an existing
    /// row to this user when the same token reappears.
    required String token,

    /// Which platform the token belongs to, sent under the `platform` wire key
    /// as the lowercase value (`ios` / `android`).
    required DevicePlatform platform,
  }) = _RegisterDeviceTokenRequest;

  factory RegisterDeviceTokenRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterDeviceTokenRequestFromJson(json);
}
