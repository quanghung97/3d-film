import 'package:flutter/foundation.dart';

/// Test keys for [AppBottomNav] (`lib/common/bottom_nav/app_bottom_nav.dart`).
abstract final class AppBottomNavKey {
  /// The navigation bar itself.
  static const bar = ValueKey<String>('common.appBottomNav.bar');

  /// One tab, addressed by its stable destination name rather than its index.
  static ValueKey<String> tab(String name) =>
      ValueKey<String>('common.appBottomNav.tab.$name');

  /// The localized label of a destination tab.
  static ValueKey<String> label(String name) =>
      ValueKey<String>('common.appBottomNav.label.$name');

  /// The selection opacity applied to a destination tab.
  static ValueKey<String> tabOpacity(String name) =>
      ValueKey<String>('common.appBottomNav.tabOpacity.$name');
}
