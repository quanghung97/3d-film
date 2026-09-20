import 'dart:io';

import 'package:freezed_annotation/freezed_annotation.dart';

/// Platform a push device token belongs to.
///
/// Wire values match the backend `DevicePlatform` enum
/// (`backend/src/modules/notifications/enums/device-platform.enum.ts`); the
/// server validates with `@IsEnum`, so an unrecognised value is rejected
/// rather than stored.
enum DevicePlatform {
  @JsonValue('ios')
  ios,
  @JsonValue('android')
  android;

  /// The platform this app is currently running on.
  ///
  /// Only iOS and Android ship push notifications, so any other host (desktop
  /// or web during development) has no device token to register and resolves
  /// to `null` rather than being reported as a wrong platform.
  static DevicePlatform? current() {
    if (Platform.isIOS) return DevicePlatform.ios;
    if (Platform.isAndroid) return DevicePlatform.android;
    return null;
  }
}
