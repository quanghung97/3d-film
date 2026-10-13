import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_action.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';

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
      NotificationActionType.synastryLetters =>
        notification.type == NotificationType.synastryAnswered
            ? _synastryAnsweredLocation({
                ...?notification.data,
                turnIdKey: action.turnId,
              })
            : _synastryLocation(action.turnId),
      NotificationActionType.paywall => Routes.paywall,
      NotificationActionType.home => Routes.home,
      NotificationActionType.askPrefill => Routes.conversationDraft,
      NotificationActionType.transitDetail ||
      NotificationActionType.unknown => null,
    };
  }

  static String? _synastryLocation(String? turnId) {
    final validId = synastryTurnIdFor({turnIdKey: turnId});
    return validId == null ? null : Routes.synastryLettersPath(validId);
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

  /// Returns a validated turn identifier from Synastry notification data.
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
        case NotificationType.askFailed:
          return Routes.conversationList;
        case NotificationType.ahaMomentReady:
          return Routes.ahaMoment;
        case NotificationType.proUpsell:
          return Routes.paywall;
        case NotificationType.vedicTip:
          return Routes.home;
        // A practice reminder is a nudge to write, so it opens Home on the
        // Journal tab. The gate (`Routes.journalPin`) handles the PIN from
        // there if the session needs unlocking — it is not the destination.
        case NotificationType.practiceReminder:
          return Routes.journalTab;
        case NotificationType.synastryAnswered:
          return _synastryAnsweredLocation(data);
        case NotificationType.synastryFailed:
          return _synastryLocation(synastryTurnIdFor(data));
        // Inspiration and career digests have no detail screen;
        // the notification sheet is the whole interaction for these types.
        case NotificationType.inspirational:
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

  static String? _synastryAnsweredLocation(Map<String, dynamic>? data) {
    final turnId = synastryTurnIdFor(data);
    if (turnId == null) return null;

    final rawStatus = data?[statusKey];
    final status = SynastryTurnStatusX.fromWireValue(
      rawStatus is String ? rawStatus : null,
    );
    return switch (status) {
      SynastryTurnStatus.answeredOpened || SynastryTurnStatus.answeredLocked =>
        Routes.synastryReadingLaunchPath(turnId),
      SynastryTurnStatus.pending ||
      SynastryTurnStatus.failed ||
      SynastryTurnStatus.answeredSealed ||
      null => Routes.synastryResultPath(turnId),
    };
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
