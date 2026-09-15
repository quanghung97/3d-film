import 'package:flutter/foundation.dart';

/// Stable widget keys for the notification-center feature.
abstract final class NotificationKey {
  static const screen = ValueKey<String>('notification.screen');
  static const scrollable = ValueKey<String>('notification.scrollable');
  static const emptyMessage = ValueKey<String>('notification.emptyMessage');
  static const loading = ValueKey<String>('notification.loading');

  static ValueKey<String> turnItem(String turnId) =>
      ValueKey<String>('notification.turnItem.$turnId');
}
