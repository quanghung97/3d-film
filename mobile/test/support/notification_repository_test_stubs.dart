import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

/// No-op implementations of the device-token half of [INotificationRepository].
///
/// Most fakes exist to exercise the notification FEED and have nothing to say
/// about push registration; mixing this in keeps them from restating two empty
/// methods each. A fake that actually cares about token registration should
/// override these and assert on them instead.
mixin NoopDeviceTokenRegistration {
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async {}

  Future<void> unregisterDeviceToken(String token) async {}
}
