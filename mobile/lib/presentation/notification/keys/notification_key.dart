import 'package:flutter/foundation.dart';

/// Stable widget keys for the notification-center feature.
abstract final class NotificationKey {
  static const screen = ValueKey<String>('notification.screen');
  static const navigationEvidence = ValueKey<String>(
    'notification.navigationEvidence',
  );
  static const scrollable = ValueKey<String>('notification.scrollable');
  static const emptyMessage = ValueKey<String>('notification.emptyMessage');
  static const loading = ValueKey<String>('notification.loading');
  static const actionError = ValueKey<String>('notification.actionError');
  static const actionRetry = ValueKey<String>('notification.actionRetry');

  static ValueKey<String> turnItem(String turnId) =>
      ValueKey<String>('notification.turnItem.$turnId');

  static ValueKey<String> turnTitle(String turnId) =>
      ValueKey<String>('notification.turnTitle.$turnId');

  static ValueKey<String> turnMetadata(String turnId) =>
      ValueKey<String>('notification.turnMetadata.$turnId');

  static ValueKey<String> turnPreview(String turnId) =>
      ValueKey<String>('notification.turnPreview.$turnId');

  static ValueKey<String> turnUnreadDot(String turnId) =>
      ValueKey<String>('notification.turnUnreadDot.$turnId');

  static ValueKey<String> turnEnvelope(String turnId) =>
      ValueKey<String>('notification.turnEnvelope.$turnId');

  static ValueKey<String> turnDivider(String turnId) =>
      ValueKey<String>('notification.turnDivider.$turnId');

  // Notification detail bottom sheet.
  static const detailSheet = ValueKey<String>('notification.detailSheet');
  static const detailScrollable = ValueKey<String>(
    'notification.detailScrollable',
  );
  static const detailBanner = ValueKey<String>('notification.detailBanner');
  static const detailBannerLabel = ValueKey<String>(
    'notification.detailBannerLabel',
  );
  static const detailCloseButton = ValueKey<String>(
    'notification.detailCloseButton',
  );
  static const detailTitle = ValueKey<String>('notification.detailTitle');
  static const detailBody = ValueKey<String>('notification.detailBody');
}
