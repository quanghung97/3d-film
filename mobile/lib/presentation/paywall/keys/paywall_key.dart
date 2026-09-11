import 'package:flutter/foundation.dart';

/// Test keys for the Paywall widgets.
abstract final class PaywallKey {
  static const closeButton = ValueKey<String>('paywall.closeButton');
  static const restoreButton = ValueKey<String>('paywall.restoreButton');
  static const startTrialButton = ValueKey<String>('paywall.startTrialButton');
  static const continueWithFreeButton = ValueKey<String>(
    'paywall.continueWithFreeButton',
  );
  static const failureToast = ValueKey<String>('paywall.failureToast');

  static ValueKey<String> planTitle(String productId) =>
      ValueKey<String>('paywall.planTitle.$productId');

  static ValueKey<String> trialDescription(String productId) =>
      ValueKey<String>('paywall.trialDescription.$productId');
}
