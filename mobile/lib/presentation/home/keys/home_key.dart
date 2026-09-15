import 'package:flutter/foundation.dart';

/// Test keys for the Home screen.
abstract final class HomeKey {
  /// The Home shell scaffold.
  static const screen = ValueKey<String>('home.screen');

  /// The onboarding image used as the Home background.
  static const background = ValueKey<String>('home.background');

  /// The page view containing the five home destinations.
  static const content = ValueKey<String>('home.content');

  /// One page body, addressed by its stable destination name.
  static ValueKey<String> tabBody(String name) =>
      ValueKey<String>('home.tabBody.$name');
}
