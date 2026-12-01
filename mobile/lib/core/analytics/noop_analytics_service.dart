import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/analytics_param.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/analytics/analytics_value.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';

/// Records nothing.
///
/// For widget tests and harnesses that mount a screen which happens to log:
/// the real service would reach the Firebase SDK, which is not initialised in
/// a test binding. Tests that assert on analytics use a recording fake
/// instead; this one exists so the uninterested majority can ignore it.
class NoopAnalyticsService implements IAnalyticsService {
  const NoopAnalyticsService();

  @override
  Future<void> logScreenView(AnalyticsScreen screen) async {}

  @override
  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<AnalyticsParam, AnalyticsValue>? parameters,
  }) async {}

  @override
  Future<void> logPurchase({
    required String productId,
    required String plan,
    required double value,
    required String currency,
  }) async {}

  @override
  Future<void> logAppStoreTransaction(String transactionId) async {}

  @override
  Future<void> setUserProperty(
    AnalyticsUserProperty property,
    AnalyticsValue? value,
  ) async {}
}
