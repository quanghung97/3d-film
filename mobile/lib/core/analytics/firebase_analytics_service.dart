import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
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
  final _pendingConversions = <String>{};

  FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

  @override
  Future<void> markTutorialPending() async {
    await conversions?.markTutorialPending();
  }

  @override
  Future<void> logCheckoutInitiated(StoreProductId productId) async {
    if (_allowed) await conversions?.initiateCheckout(productId);
  }

  @override
  Future<void> logScreenView(AnalyticsScreen screen) async {
    if (screen == AnalyticsScreen.chart || screen == AnalyticsScreen.home) {
      await conversions?.completeTutorialOnMainEntry();
    }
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
    VerifiedPurchaseEnvironment? purchaseEnvironment,
  }) async {
    if (!_allowed) return;
    final isTrial =
        event == AnalyticsEvent.startTrial ||
        event == AnalyticsEvent.startTrialSandbox;
    final sandbox =
        event == AnalyticsEvent.startTrialSandbox ||
        event == AnalyticsEvent.purchaseSandbox;
    final conversion = isTrial || sandbox;
    try {
      final id = parameters?[AnalyticsParam.eventId]?.wireValue;
      if (conversion) {
        final expected = sandbox
            ? VerifiedPurchaseEnvironment.sandbox
            : VerifiedPurchaseEnvironment.production;
        if (purchaseEnvironment != expected ||
            id is! String ||
            !await _claimConversion(isTrial ? 'start_trial' : 'purchase', id)) {
          return;
        }
      }
      if (!_allowed) return;
      // Never serialize financial or unrelated parameters for test events.
      final wireParameters = parameters?.entries.where(
        (entry) =>
            !sandbox ||
            const {
              AnalyticsParam.eventId,
              AnalyticsParam.productId,
              AnalyticsParam.plan,
            }.contains(entry.key),
      );
      await _analytics.logEvent(
        name: event.wireName,
        parameters: wireParameters == null
            ? null
            : Map.fromEntries(
                wireParameters.map(
                  (entry) =>
                      MapEntry(entry.key.wireName, entry.value.wireValue),
                ),
              ),
      );
      final productId = parameters?[AnalyticsParam.productId]?.wireValue;
      if (conversion && id is String && productId is String) {
        if (isTrial) {
          await conversions?.trial(
            environment: purchaseEnvironment!,
            eventId: id,
            productId: productId,
          );
        } else {
          await conversions?.sandboxPurchase(eventId: id, productId: productId);
        }
      }
    } catch (error, stackTrace) {
      _report('log "${event.wireName}"', error, stackTrace);
    }
    if (event == AnalyticsEvent.signUp) {
      final method = parameters?[AnalyticsParam.method]?.wireValue;
      if (method is String) await conversions?.registration(method);
    } else if (event == AnalyticsEvent.paywallView) {
      await conversions?.viewPaywall();
    }
  }

  // Persist the claim before any SDK call. An ambiguous SDK outcome must not
  // replay a conversion after relaunch, including across sandbox/production.
  Future<bool> _claimConversion(String kind, String id) async {
    if (!_allowed || !RegExp(r'^[a-f0-9]{64}$').hasMatch(id)) return false;
    final key = 'analytics.$kind.v1.$id';
    if (!_pendingConversions.add(key)) return false;
    try {
      if (await _store.read(key) != null || !_allowed) return false;
      await _store.write(key, 'claimed');
      return _allowed;
    } finally {
      _pendingConversions.remove(key);
    }
  }

  @override
  Future<void> logPurchase({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
    required String plan,
    required double value,
    required String currency,
  }) async {
    if (!_allowed ||
        environment != VerifiedPurchaseEnvironment.production ||
        !value.isFinite ||
        value <= 0 ||
        !RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
      return;
    }
    try {
      if (!await _claimConversion('purchase', eventId)) return;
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
  Future<void> logAppStoreTransaction(
    String transactionId, {
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
  }) async {
    if (!_allowed ||
        environment != VerifiedPurchaseEnvironment.production ||
        transactionId.isEmpty ||
        sha256
                .convert(utf8.encode('astara:purchase:apple:$transactionId'))
                .toString() !=
            eventId) {
      return;
    }
    try {
      if (!await _claimConversion('purchase', eventId)) return;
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
