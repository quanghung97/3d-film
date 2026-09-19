import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';

/// Accesses the current user's in-app notification metadata.
abstract interface class INotificationRepository {
  static const defaultPageSize = 20;

  /// Returns the number of sent notifications not yet marked as read.
  Future<int> getUnreadCount();

  /// Returns one offset-paginated page of the notification feed, newest
  /// first.
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = defaultPageSize,
  });

  /// Marks one notification as read.
  Future<void> markRead(String notificationId);
}
