import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/analytics_param.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/analytics/analytics_value.dart';

/// Product-analytics seam owned by the app.
///
/// Wrapping the vendor SDK behind this interface keeps `firebase_analytics`
/// out of the presentation layer and lets tests assert on what was logged
/// without touching a real SDK — the same shape as [SecureStore].
///
/// Everything crossing this boundary is typed: an [AnalyticsEvent], an
/// [AnalyticsUserProperty], [AnalyticsParam] keys and [AnalyticsValue] values.
/// That is deliberate. Firebase silently drops an unknown event name and
/// throws on a `bool` parameter, and since these methods swallow their own
/// errors either mistake would ship as permanently missing data. The types
/// make both unrepresentable rather than merely discouraged.
abstract interface class IAnalyticsService {
  /// Persists the verified onboarding milestone before navigating to main content.
  Future<void> markTutorialPending();

  /// Reports a nonfinancial Meta checkout intent for an approved product.
  Future<void> logCheckoutInitiated(StoreProductId productId);

  /// Records Firebase's built-in screen_view with stable name/class dimensions.
  Future<void> logScreenView(AnalyticsScreen screen);

  /// Records [event] with optional typed [parameters].
  ///
  /// Analytics is observational: a failure here must never surface to the user
  /// or interrupt the flow being measured, so implementations swallow their
  /// own errors rather than throwing at the call site.
  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<AnalyticsParam, AnalyticsValue>? parameters,
    VerifiedPurchaseEnvironment? purchaseEnvironment,
  });

  /// Records Sheet 1 #37 `subscription_purchase`.
  ///
  /// Separate from [logEvent] because that row is typed `purchase`, not
  /// `log_event`: it must reach Firebase's own purchase event so the value
  /// lands in revenue reporting instead of a custom event Firebase does not
  /// recognise as money.
  ///
  /// [value] and [currency] travel together — Firebase rejects one without
  /// the other — so both are required.
  Future<void> logPurchase({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
    required String plan,
    required double value,
    required String currency,
  });

  /// Records a verified StoreKit 2 transaction as `in_app_purchase`.
  /// Use instead of [logPurchase] for the same App Store transaction so revenue
  /// is not counted twice. SDK failures remain observational.
  Future<void> logAppStoreTransaction(
    String transactionId, {
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
  });

  /// Sets [property] to [value], or clears it when [value] is null.
  ///
  /// [AnalyticsUserProperty.userId] is routed to the SDK's dedicated user-id
  /// API rather than being set as an ordinary property, because Firebase
  /// reserves it.
  Future<void> setUserProperty(
    AnalyticsUserProperty property,
    AnalyticsValue? value,
  );
}
