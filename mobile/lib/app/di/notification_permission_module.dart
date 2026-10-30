import 'package:injectable/injectable.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/domain/notification/i_notification_permission_manager.dart';

@module
abstract class NotificationPermissionModule {
  @lazySingleton
  INotificationPermissionManager notificationPermissionManager(
    PushNotificationService service,
  ) => service;
}
