import 'package:flutter/foundation.dart';

/// Test keys for the Paywall widgets.
abstract final class PaywallKey {
  static ValueKey<String> planTitle(String productId) =>
      ValueKey<String>('paywall.planTitle.$productId');

  static ValueKey<String> trialDescription(String productId) =>
      ValueKey<String>('paywall.trialDescription.$productId');
}
