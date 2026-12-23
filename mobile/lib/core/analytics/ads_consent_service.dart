import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:astara/core/analytics/ads_consent_policy.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';

/// Device-scoped permission for app measurement. A fresh store-country lookup
/// is required before regional defaults apply. iOS ATT is a separate gate.
@lazySingleton
final class AdsConsentService extends ChangeNotifier {
  AdsConsentService(this._store);

  static const _key = 'ads.measurement_consent.v1';
  final SecureStore _store;
  final meta = FacebookAppEvents();
  Future<void>? _initialization;
  Future<void> _updates = Future<void>.value();
  String? _country;
  bool? _decision;
  bool _resolved = false;
  bool _promptClaimed = false;
  bool _metaInitialized = false;
  bool _metaActivated = false;
  bool _analyticsAllowed = false;
  bool _advertisingAllowed = false;
  bool _metaMeasurementAllowed = false;
  int _revision = 0;

  bool? get decision => _decision;
  bool get analyticsAllowed => _analyticsAllowed;
  bool get advertisingAllowed => _advertisingAllowed;

  /// Meta can measure SKAN conversions without IDFA on iOS after consent.
  /// Only opens once the SDK's measurement settings have been applied.
  bool get metaMeasurementAllowed => _metaMeasurementAllowed;
  bool get _mayMeasureMeta => defaultTargetPlatform == TargetPlatform.iOS
      ? _analyticsAllowed
      : _advertisingAllowed;
  bool get mayRequestTracking =>
      _resolved && AdsConsentPolicy.allows(_country, _decision);
  bool get needsPrompt =>
      _resolved &&
      _decision == null &&
      AdsConsentPolicy.requiresChoice(_country);

  bool claimPrompt() {
    if (!needsPrompt || _promptClaimed) return false;
    _promptClaimed = true;
    return true;
  }

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    String? stored;
    try {
      stored = await _store.read(_key);
    } catch (error, stack) {
      appTalker.error('Measurement preference unavailable', error, stack);
    }
    await _lookupCountry();
    if (_revision == 0) {
      _decision = switch (stored) {
        'allow' => true,
        'deny' => false,
        _ => null,
      };
    }
    _resolved = true;
    await _enqueue(_apply);
  }

  Future<void> _lookupCountry() async {
    try {
      const debugRegion = String.fromEnvironment('CONSENT_REGION_OVERRIDE');
      _country = !kReleaseMode && debugRegion.isNotEmpty
          ? debugRegion
          : await InAppPurchase.instance.countryCode().timeout(
              const Duration(seconds: 3),
            );
    } catch (error, stack) {
      appTalker.error(
        'Store country unavailable for measurement',
        error,
        stack,
      );
    }
  }

  Future<void> setDecision(bool allowed) {
    final revision = ++_revision;
    _decision = allowed;
    _analyticsAllowed = false;
    _advertisingAllowed = false;
    _metaMeasurementAllowed = false;
    notifyListeners();
    return _enqueue(() async {
      try {
        await _store.write(_key, allowed ? 'allow' : 'deny');
      } catch (error, stack) {
        if (revision == _revision) _decision = false;
        appTalker.error(
          'Measurement preference could not be saved',
          error,
          stack,
        );
      }
      if (revision == _revision) await _apply();
    });
  }

  Future<void> refresh() => _enqueue(() async {
    final revision = _revision;
    if (_resolved && !AdsConsentPolicy.hasKnownCountry(_country)) {
      await _lookupCountry();
    }
    if (revision == _revision) await _apply();
  });

  /// Facebook sign-in still works without permission to measure ads.
  Future<void> prepareFacebookLogin() => _enqueue(() async {
    await _initializeMeta();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await meta.setSKAdNetworkReportEnabled(_metaMeasurementAllowed);
    }
  });

  Future<void> _initializeMeta() async {
    if (_metaInitialized) return;
    await meta.initializeSdk();
    _metaInitialized = true;
  }

  Future<void> _apply() async {
    final revision = _revision;
    bool current() => revision == _revision;
    final allowsAnalytics =
        _resolved && AdsConsentPolicy.allows(_country, _decision);
    var allowsAds = allowsAnalytics;
    if (allowsAds && defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        allowsAds =
            await AppTrackingTransparency.trackingAuthorizationStatus ==
            TrackingStatus.authorized;
      } catch (_) {
        allowsAds = false;
      }
    }
    if (!current()) return;
    final firebase = FirebaseAnalytics.instance;
    _analyticsAllowed = false;
    _advertisingAllowed = false;
    _metaMeasurementAllowed = false;
    try {
      if (!allowsAnalytics) await firebase.setAnalyticsCollectionEnabled(false);
      if (!current()) return;
      await firebase.setConsent(
        analyticsStorageConsentGranted: allowsAnalytics,
        adStorageConsentGranted: allowsAds,
        adUserDataConsentGranted: allowsAds,
        adPersonalizationSignalsConsentGranted: allowsAds,
      );
      if (!current()) return;
      if (allowsAnalytics) await firebase.setAnalyticsCollectionEnabled(true);
      if (!current()) return;
      _analyticsAllowed = allowsAnalytics;
      _advertisingAllowed = allowsAds;
    } catch (error, stack) {
      appTalker.error(
        'Firebase measurement consent update failed',
        error,
        stack,
      );
    }
    try {
      if (_mayMeasureMeta) await _initializeMeta();
      if (_metaInitialized) {
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // SKAN is privacy-preserving attribution and does not require IDFA.
          // Enable the reporter before activation, only with measurement consent.
          await meta.setSKAdNetworkReportEnabled(_mayMeasureMeta);
        }
        await meta.setAdvertiserIdCollectionEnabled(_advertisingAllowed);
        if (defaultTargetPlatform == TargetPlatform.android) {
          // Meta Android drops session events when auto-logging is disabled.
          // Disable automatic IAP reporting in Meta Events Manager.
          if (!_advertisingAllowed) {
            await meta.setFlushBehavior(FlushBehavior.explicitOnly);
          }
          await meta.setAutoLogAppEventsEnabled(_advertisingAllowed);
          if (_advertisingAllowed) {
            await meta.setFlushBehavior(FlushBehavior.auto);
          }
        }
        if (_mayMeasureMeta && !_metaActivated) {
          await meta.activateApp();
          if (_mayMeasureMeta) await meta.flush();
          _metaActivated = true;
        }
        if (!_mayMeasureMeta) _metaActivated = false;
        _metaMeasurementAllowed = _mayMeasureMeta && _metaActivated;
      }
    } catch (error, stack) {
      appTalker.error('Meta measurement consent update failed', error, stack);
    }
    notifyListeners();
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    final next = _updates.then((_) => operation());
    _updates = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}
