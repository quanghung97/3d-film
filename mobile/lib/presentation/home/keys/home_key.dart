import 'package:flutter/foundation.dart';

/// Test keys for the Home screen.
abstract final class HomeKey {
  /// The Home shell scaffold.
  static const screen = ValueKey<String>('home.screen');

  /// The onboarding image used as the Home background.
  static const background = ValueKey<String>('home.background');

  /// The page view containing the five home destinations.
  static const content = ValueKey<String>('home.content');

  /// The button that opens the notification center from the Home header.
  static const notificationButton = ValueKey<String>('home.notificationButton');

  /// The unread marker shown on the notification button.
  static const notificationBadge = ValueKey<String>('home.notificationBadge');

  /// One page body, addressed by its stable destination name.
  static ValueKey<String> tabBody(String name) =>
      ValueKey<String>('home.tabBody.$name');
}
