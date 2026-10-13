import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';

/// Accesses the current user's in-app notification metadata.
abstract interface class INotificationRepository {
  static const defaultPageSize = 20;

  /// Returns the number of sent notifications not yet marked as read.
  Future<int> getUnreadCount();

  /// Resolves one notification through the current user's owned resource.
  Future<NotificationEntity> getNotification(String notificationId);

  /// Returns one offset-paginated page of the notification feed, newest
  /// first.
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = defaultPageSize,
  });

  /// Marks one notification as read.
  Future<void> markRead(String notificationId);

  /// Returns the account-level preference that controls backend FCM delivery.
  Future<bool> getPushNotificationsEnabled();

  /// Updates the account-level preference without deleting device tokens.
  Future<bool> setPushNotificationsEnabled(bool enabled);

  /// Registers this device's push token so the backend can deliver to it.
  ///
  /// Safe to call repeatedly with the same token: the server reassigns the
  /// existing row rather than rejecting a duplicate.
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  });

  /// Stops delivery to this device's push token.
  ///
  /// Must be called while the session is still valid — once the tokens are
  /// cleared the request can no longer authenticate.
  Future<void> unregisterDeviceToken(String token);
}
