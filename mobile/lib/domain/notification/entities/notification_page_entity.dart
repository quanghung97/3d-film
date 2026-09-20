import 'package:lifelight/domain/notification/entities/notification_entity.dart';

/// One offset-paginated page of the notification feed returned by the
/// repository.
class NotificationPageEntity {
  const NotificationPageEntity({
    required this.notifications,
    required this.hasNextPage,
  });

  /// Notifications in newest-first order for the requested page.
  final List<NotificationEntity> notifications;

  /// Whether the server has another page after this one.
  final bool hasNextPage;
}
