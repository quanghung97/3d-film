import 'package:flutter/foundation.dart';

/// Test keys for the Home screen.
abstract final class HomeKey {
  /// The Home shell scaffold.
  static const screen = ValueKey<String>('home.screen');

  /// The onboarding image used as the Home background.
  static const background = ValueKey<String>('home.background');

  /// The stack containing the five placeholder tab bodies.
  static const content = ValueKey<String>('home.content');

  /// One placeholder body, addressed by its stable destination name.
  static ValueKey<String> tabBody(String name) =>
      ValueKey<String>('home.tabBody.$name');
}
