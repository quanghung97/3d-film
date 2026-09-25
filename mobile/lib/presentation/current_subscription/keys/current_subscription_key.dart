import 'package:flutter/foundation.dart';

/// Test keys for the Current Subscription widgets.
abstract final class CurrentSubscriptionKey {
  static const screen = ValueKey<String>('currentSubscription.screen');
  static const background = ValueKey<String>('currentSubscription.background');
  static const card = ValueKey<String>('currentSubscription.card');
  static const cardShimmer = ValueKey<String>(
    'currentSubscription.cardShimmer',
  );
  static const planName = ValueKey<String>('currentSubscription.planName');
  static const statusBadge = ValueKey<String>(
    'currentSubscription.statusBadge',
  );
  static const renewalLine = ValueKey<String>(
    'currentSubscription.renewalLine',
  );
  static const price = ValueKey<String>('currentSubscription.price');
  static const billingPeriod = ValueKey<String>(
    'currentSubscription.billingPeriod',
  );
  static const thanksNote = ValueKey<String>('currentSubscription.thanksNote');
  static const featuresHeading = ValueKey<String>(
    'currentSubscription.featuresHeading',
  );
  static const featureList = ValueKey<String>(
    'currentSubscription.featureList',
  );

  static ValueKey<String> featureItem(int index) =>
      ValueKey<String>('currentSubscription.featureItem.$index');
}
