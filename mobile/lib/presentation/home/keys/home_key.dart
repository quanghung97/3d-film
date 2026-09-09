import 'package:flutter/foundation.dart';

/// Test keys for the Home screen.
abstract final class HomeKey {
  static const title = ValueKey<String>('home.title');
  static const viewPaywall = ValueKey<String>('home.viewPaywall');
  static const viewPaywallLabel = ValueKey<String>('home.viewPaywallLabel');
}
