import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';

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

  /// Returns the route location for [notification], or `null` when its type
  /// has no reachable destination.
  static String? locationFor(NotificationEntity notification) =>
      _locationFor(notification.type, notification.data);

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

  /// Returns a validated turn identifier from Synastry notification data.
  ///
  /// The identifier is the only Synastry-specific value a push is allowed to
  /// carry. The current turn status must still be read from the API before a
  /// destination screen can be chosen.
  static String? synastryTurnIdFor(Map<String, dynamic>? data) {
    final turnId = data?[turnIdKey];
    if (turnId is! String || !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(turnId)) {
      return null;
    }
    return turnId;
  }

  static String? _locationFor(
    NotificationType type,
    Map<String, dynamic>? data,
  ) {
    try {
      switch (type) {
        case NotificationType.askAnswered:
          final turnId = data?[turnIdKey];
          if (turnId is! String || turnId.isEmpty) return null;
          return Routes.conversationDetail.replaceFirst(
            ':conversationId',
            turnId,
          );
        case NotificationType.askFailed:
          return Routes.conversationList;
        case NotificationType.ahaMomentReady:
          return Routes.ahaMoment;
        case NotificationType.proUpsell:
          return Routes.paywall;
        // A practice reminder is a nudge to write, so it opens Home on the
        // Journal tab. The gate (`Routes.journalPin`) handles the PIN from
        // there if the session needs unlocking — it is not the destination.
        case NotificationType.practiceReminder:
          return Routes.journalTab;
        case NotificationType.synastryAnswered:
        case NotificationType.synastryFailed:
          final turnId = synastryTurnIdFor(data);
          if (turnId == null) return null;
          return Routes.synastryLettersPath(turnId);
        // Inspiration, the weekly tip and career digest have no detail screen;
        // the notification sheet is the whole interaction for these types.
        case NotificationType.inspirational:
        case NotificationType.vedicTip:
        case NotificationType.careerUpdate:
        case NotificationType.unknown:
          return null;
      }
    } catch (e) {
      appTalker.error('Failed to determine location for notification', e);
      return null;
    }
  }

  /// Navigates to [notification]'s destination when it has one.
  static void follow(BuildContext context, NotificationEntity notification) {
    try {
      final location = locationFor(notification);
      if (location == null) return;
      context.push(location);
    } catch (e) {
      appTalker.error('Failed to follow notification', e);
    }
  }
}
