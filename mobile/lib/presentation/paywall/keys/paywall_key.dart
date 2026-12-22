import 'package:flutter/foundation.dart';

/// Test keys for the Paywall widgets.
abstract final class PaywallKey {
  static const description = ValueKey<String>('paywall.description');
  static const cancellationDisclosure = ValueKey<String>(
    'paywall.cancellationDisclosure',
  );

  static ValueKey<String> billingCycle(String productId) =>
      ValueKey<String>('paywall.billingCycle.$productId');

  static const annualSavings = ValueKey<String>('paywall.annualSavings');
  static const closeButton = ValueKey<String>('paywall.closeButton');
  static const restoreButton = ValueKey<String>('paywall.restoreButton');
  static const startTrialButton = ValueKey<String>('paywall.startTrialButton');
  static const continueWithFreeButton = ValueKey<String>(
    'paywall.continueWithFreeButton',
  );
  static const failureToast = ValueKey<String>('paywall.failureToast');
  static const successToast = ValueKey<String>('paywall.successToast');
  static const scrollView = ValueKey<String>('paywall.scrollView');
  static const featureChipsScroll = ValueKey<String>(
    'paywall.featureChipsScroll',
  );

  static ValueKey<String> planCard(String productId) =>
      ValueKey<String>('paywall.planCard.$productId');

  static ValueKey<String> planPrice(String productId) =>
      ValueKey<String>('paywall.planPrice.$productId');

  static ValueKey<String> planTitle(String productId) =>
      ValueKey<String>('paywall.planTitle.$productId');

  static ValueKey<String> trialDescription(String productId) =>
      ValueKey<String>('paywall.trialDescription.$productId');
}
