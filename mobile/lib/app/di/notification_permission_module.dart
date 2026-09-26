import 'package:injectable/injectable.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';

@module
abstract class NotificationPermissionModule {
  @lazySingleton
  INotificationPermissionManager notificationPermissionManager(
    PushNotificationService service,
  ) => service;
}
