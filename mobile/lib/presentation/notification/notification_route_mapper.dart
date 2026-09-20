import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';

/// Resolves a notification's deep-link destination.
///
/// Targets follow `docs/srs/07-screen/screens/S-09-01-inapp-notifications.md`.
/// Types whose destination screen does not exist in [Routes] yet resolve to
/// `null`: the detail sheet is the whole interaction for those.
class NotificationRouteMapper {
  const NotificationRouteMapper._();

  /// The `data` key carrying the originating turn id, when the server sends
  /// one. Producers currently pass it as `args`, which the backend strips
  /// before serialising, so this is absent in practice today.
  static const turnIdKey = 'turnId';

  /// Returns the route location for [notification], or `null` when its type
  /// has no reachable destination.
  static String? locationFor(NotificationEntity notification) {
    switch (notification.type) {
      case NotificationType.askAnswered:
        final turnId = notification.data?[turnIdKey];
        if (turnId is! String || turnId.isEmpty) return null;
        return Routes.conversationDetail.replaceFirst(
          ':conversationId',
          turnId,
        );
      case NotificationType.askFailed:
        return Routes.conversationList;
      case NotificationType.ahaMomentReady:
        return Routes.ahaMoment;
      // No journal (S-05-01) or synastry (S-10-01/02) route exists yet, and an
      // inspirational tip has no destination by design.
      case NotificationType.practiceReminder:
      case NotificationType.synastryAnswered:
      case NotificationType.synastryFailed:
      case NotificationType.inspirational:
      case NotificationType.unknown:
        return null;
    }
  }

  /// Navigates to [notification]'s destination when it has one.
  static void follow(BuildContext context, NotificationEntity notification) {
    final location = locationFor(notification);
    if (location == null) return;
    context.push(location);
  }
}
