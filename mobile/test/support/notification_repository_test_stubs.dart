import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';

/// No-op implementations of the push-control half of [INotificationRepository].
///
/// Most fakes exist to exercise the notification FEED and have nothing to say
/// about push registration or account opt-in; mixing this in keeps them from
/// restating empty methods. A fake that actually cares about push behavior
/// should override these and assert on them instead.
mixin NoopDeviceTokenRegistration {
  Future<NotificationEntity> getNotification(String notificationId) =>
      Future.error(UnimplementedError('This fake does not resolve pushes'));

  Future<bool> getPushNotificationsEnabled() async => true;

  Future<bool> setPushNotificationsEnabled(bool enabled) async => enabled;

  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async {}

  Future<void> unregisterDeviceToken(String token) async {}
}
