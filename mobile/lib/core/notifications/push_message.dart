import 'package:flutter/foundation.dart';

/// A push notification as the FCM transport received it.
///
/// Deliberately not a `RemoteMessage`: everything outside
/// `core/notifications` depends on the wire payload and the displayable copy,
/// never on the Firebase SDK's types. The transport does not interpret any of
/// these values — the app's route mapper and toast do.
@immutable
class PushMessage {
  const PushMessage({
    required this.data,
    this.messageId,
    this.title,
    this.body,
  });

  /// The push's `data` bag, exactly as the server sent it.
  ///
  /// Carries the routing keys (`type`, `turnId`, `notificationId`) that the
  /// app's notification route mapper reads. Left as `Map<String, dynamic>`
  /// because an older client must tolerate a newer server's unknown keys.
  final Map<String, dynamic> data;

  /// The trusted recipient set by the backend. Missing or malformed legacy
  /// ownership is unknown, so the app must not display or follow the push.
  String? get recipientUserId {
    final value = data['recipientUserId'];
    return value is String && value.isNotEmpty ? value : null;
  }

  /// FCM's identifier for this delivery (`RemoteMessage.messageId`), or `null`
  /// when the platform supplies none.
  ///
  /// The most specific way to recognise a repeated delivery of one push.
  final String? messageId;

  /// The notification's display title (`notification.title`).
  ///
  /// `null` for a data-only push, which has nothing to show the user.
  final String? title;

  /// The notification's display body (`notification.body`).
  ///
  /// `null` for a data-only push.
  final String? body;
}
