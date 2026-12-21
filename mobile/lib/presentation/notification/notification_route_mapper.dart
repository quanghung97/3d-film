import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/notification/entities/notification_action.dart';

/// Resolves a notification's deep-link destination.
///
/// Targets follow `docs/srs/07-screen/screens/S-09-01-inapp-notifications.md`.
/// Types whose destination screen does not exist in [Routes] yet resolve to
/// `null`: the detail sheet is the whole interaction for those.
class NotificationRouteMapper {
  const NotificationRouteMapper._();

  /// The `data` key carrying the originating turn id, when the server sends
  /// one. Present both in the feed's `data` and in an FCM push payload.
  static const turnIdKey = 'turnId';

  /// The FCM `data` key naming the notification's type.
  static const typeKey = 'type';

  /// The current Synastry turn lifecycle in an answered notification.
  static const statusKey = 'status';

  /// Returns the route location for [notification], or `null` when its type
  /// has no reachable destination.
  static String? locationFor(NotificationEntity notification) {
    final action = notification.action;
    if (action == null) {
      return _locationFor(notification.type, notification.data);
    }
    if (action.version != 1) return null;
    return switch (action.type) {
      NotificationActionType.letters => Routes.conversationList,
      NotificationActionType.paywall => Routes.paywall,
      NotificationActionType.home => null,
      NotificationActionType.askPrefill => Routes.conversationDraft,
      NotificationActionType.synastryLetters ||
      NotificationActionType.calendar ||
      NotificationActionType.transitDetail ||
      NotificationActionType.unknown => null,
    };
  }

  /// Returns the route location for a tapped FCM push, from its `data` bag.
  ///
  /// The push payload is a loose `Map<String, dynamic>` rather than a typed
  /// response, so the type is decoded from its wire string. A payload naming a
  /// type this build does not know resolves to `null` and navigates nowhere —
  /// an older client must not crash on a newer server's notification.
  static String? locationForPushData(Map<String, dynamic> data) {
    final rawType = data[typeKey];
    final type = NotificationType.fromWireValue(
      rawType is String ? rawType : null,
    );
    return _locationFor(type, data);
  }

  static String? _locationFor(
    NotificationType type,
    Map<String, dynamic>? data,
  ) {
    try {
      switch (type) {
        case NotificationType.askAnswered:
        case NotificationType.askFailed:
          return Routes.conversationList;
        case NotificationType.filmReady:
          return Routes.birthChart;
        case NotificationType.proUpsell:
          return Routes.paywall;
        // These screens were retired; a tap only opens the app.
        case NotificationType.ahaMomentReady:
        case NotificationType.dailyCalendar:
        case NotificationType.vedicTip:
        case NotificationType.synastryAnswered:
        case NotificationType.synastryFailed:
        case NotificationType.careerUpdate:
        case NotificationType.dashaUpcoming:
        case NotificationType.upcomingEvent:
        case NotificationType.unknown:
          return null;
      }
    } catch (e) {
      appTalker.error('Failed to determine location for notification', e);
      return null;
    }
  }

  /// Navigates to [notification]'s destination when it has one.
  static Future<void> follow(
    BuildContext context,
    NotificationEntity notification,
  ) async {
    try {
      final location = locationFor(notification);
      if (location == null) return;
      await context.push<void>(location);
    } catch (e) {
      appTalker.error('Failed to follow notification', e);
    }
  }
}
