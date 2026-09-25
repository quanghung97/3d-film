import 'package:lifelight/core/analytics/i_analytics_service.dart';

/// Records nothing.
///
/// For widget tests and harnesses that mount a screen which happens to log:
/// the real service would reach the Firebase SDK, which is not initialised in
/// a test binding. Tests that assert on analytics use a recording fake
/// instead; this one exists so the uninterested majority can ignore it.
class NoopAnalyticsService implements IAnalyticsService {
  const NoopAnalyticsService();

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {}
}
