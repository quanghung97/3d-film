/// Product-analytics seam owned by the app.
///
/// Wrapping the vendor SDK behind this interface keeps `firebase_analytics`
/// out of the presentation layer and lets tests assert on what was logged
/// without touching a real SDK — the same shape as [SecureStore].
abstract interface class IAnalyticsService {
  /// Records [name] with optional [parameters].
  ///
  /// Analytics is observational: a failure here must never surface to the
  /// user or interrupt the flow being measured, so implementations swallow
  /// their own errors rather than throwing at the call site.
  Future<void> logEvent(String name, {Map<String, Object>? parameters});
}
