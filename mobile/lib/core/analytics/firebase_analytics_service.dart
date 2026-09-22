import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';

/// Firebase-backed [IAnalyticsService].
///
/// `Firebase.initializeApp` already runs in `main.dart`, so nothing extra has
/// to be bootstrapped here.
@LazySingleton(as: IAnalyticsService)
class FirebaseAnalyticsService implements IAnalyticsService {
  FirebaseAnalyticsService();

  FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (error, stackTrace) {
      // Measurement must never break the thing being measured: a failed log
      // would otherwise propagate into a PIN unlock or an entry save. Report
      // in debug so a broken event name is still noticed during development.
      if (kDebugMode) {
        debugPrint('analytics: failed to log "$name": $error\n$stackTrace');
      }
    }
  }
}
