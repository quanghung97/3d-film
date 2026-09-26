import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';

/// Platform-neutral contract for reading and changing notification access.
abstract interface class INotificationPermissionManager {
  Future<NotificationPermissionState> getNotificationPermission();

  Future<NotificationPermissionState> requestNotificationPermission();

  Future<void> openNotificationSettings();
}
