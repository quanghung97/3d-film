import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/analytics/ads_conversion_reporter.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/analytics_param.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/analytics/analytics_value.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/storage/secure_store.dart';

/// Firebase-backed [IAnalyticsService].
///
/// `Firebase.initializeApp` already runs in `main.dart`, so nothing extra has
/// to be bootstrapped here.
@LazySingleton(as: IAnalyticsService)
class FirebaseAnalyticsService implements IAnalyticsService {
  FirebaseAnalyticsService(this._store, {this.consent, this.conversions});

  final SecureStore _store;
  final AdsConsentService? consent;
  final AdsConversionReporter? conversions;
  bool get _allowed => consent?.analyticsAllowed ?? true;
  final _pendingTrials = <String>{};

  FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

  @override
  Future<void> logScreenView(AnalyticsScreen screen) async {
    if (!_allowed) return;
    try {
      await _analytics.logScreenView(
        screenName: screen.screenName,
        screenClass: screen.screenClass,
      );
    } catch (error, stackTrace) {
      _report('log screen "${screen.screenName}"', error, stackTrace);
    }
  }

  @override
  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<AnalyticsParam, AnalyticsValue>? parameters,
  }) async {
    if (!_allowed) return;
    String? trialEventId;
    try {
      if (event == AnalyticsEvent.startTrial) {
        final id = parameters?[AnalyticsParam.eventId]?.wireValue;
        if (id is! String ||
            !RegExp(r'^[a-f0-9]{64}$').hasMatch(id) ||
            !_pendingTrials.add(id)) {
          return;
        }
        trialEventId = id;
        final key = 'analytics.start_trial.v1.$id';
        if (await _store.read(key) != null || !_allowed) return;
        // Claim before enqueue: never retry an ambiguously accepted conversion.
        // A crash here can lose an event; Firebase custom events have no ack/dedupe API.
        await _store.write(key, 'claimed');
      }
      if (!_allowed) return;
      await _analytics.logEvent(
        name: event.wireName,
        parameters: parameters?.map(
          (param, value) => MapEntry(param.wireName, value.wireValue),
        ),
      );
      final productId = parameters?[AnalyticsParam.productId]?.wireValue;
      if (trialEventId != null && productId is String) {
        await conversions?.trial(eventId: trialEventId, productId: productId);
      }
    } catch (error, stackTrace) {
      _report('log "${event.wireName}"', error, stackTrace);
    } finally {
      if (trialEventId != null) _pendingTrials.remove(trialEventId);
    }
    if (event == AnalyticsEvent.signUp) {
      final method = parameters?[AnalyticsParam.method]?.wireValue;
      if (method is String) await conversions?.registration(method);
    }
  }

  @override
  Future<void> logPurchase({
    required String productId,
    required String plan,
    required double value,
    required String currency,
  }) async {
    if (!_allowed) return;
    try {
      await _analytics.logPurchase(
        value: value,
        currency: currency,
        items: [AnalyticsEventItem(itemId: productId, itemName: plan)],
        parameters: {
          AnalyticsParam.productId.wireName: productId,
          AnalyticsParam.plan.wireName: plan,
        },
      );
    } catch (error, stackTrace) {
      _report('log purchase "$productId"', error, stackTrace);
    }
  }

  @override
  Future<void> logAppStoreTransaction(String transactionId) async {
    if (!_allowed) return;
    try {
      await _analytics.logTransaction(transactionId);
    } catch (error, stackTrace) {
      _report('log App Store transaction', error, stackTrace);
    }
  }

  @override
  Future<void> setUserProperty(
    AnalyticsUserProperty property,
    AnalyticsValue? value,
  ) async {
    // Logout must clear identity even when collection is off.
    if (!_allowed &&
        !(property == AnalyticsUserProperty.userId && value == null)) {
      return;
    }
    try {
      final wireValue = value?.wireValue.toString();
      // Firebase reserves the user id and rejects it as an ordinary property.
      if (property == AnalyticsUserProperty.userId) {
        await _analytics.setUserId(id: wireValue);
        return;
      }
      await _analytics.setUserProperty(
        name: property.wireName,
        value: wireValue,
      );
    } catch (error, stackTrace) {
      _report('set property "${property.wireName}"', error, stackTrace);
    }
  }

  /// Measurement must never break the thing being measured: a failed log would
  /// otherwise propagate into a PIN unlock or an entry save. Report in debug so
  /// a broken event name is still noticed during development.
  void _report(String action, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      debugPrint('analytics: failed to $action: $error\n$stackTrace');
    }
  }
}
