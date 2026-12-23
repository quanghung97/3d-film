import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/analytics/tiktok_ads_events.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:injectable/injectable.dart';

/// Sends completed registrations and verified billing conversions.
/// It never forwards an account ID or receipt.
@lazySingleton
final class AdsConversionReporter {
  AdsConversionReporter(this._consent, this._tiktok, this._store);

  final AdsConsentService _consent;
  final TikTokAdsEvents _tiktok;
  final SecureStore _store;
  final _claimed = <String>{};
  static const _tutorialKey = 'ads.meta.complete_tutorial.v1';
  Future<void>? _tutorialMarking;
  bool _tutorialConsuming = false;
  bool _tutorialConsumed = false;

  /// Only the successful final onboarding checkpoint creates this marker.
  Future<void> markTutorialPending() => _tutorialMarking ??= _markTutorial();

  Future<void> _markTutorial() async {
    try {
      if (await _store.read(_tutorialKey) == null) {
        await _store.write(_tutorialKey, 'pending');
      }
    } catch (error, stack) {
      appTalker.error('Meta tutorial marker failed', error, stack);
    }
  }

  /// The first painted main Chart/Home is the tutorial completion occurrence.
  /// Consume even on refusal, so a later consent change cannot replay it.
  Future<void> completeTutorialOnMainEntry() async {
    if (_tutorialConsuming || _tutorialConsumed) return;
    _tutorialConsuming = true;
    final allowedAtEntry = _consent.metaMeasurementAllowed;
    try {
      await _tutorialMarking;
      final marker = await _store.read(_tutorialKey);
      if (marker == 'consumed') _tutorialConsumed = true;
      if (marker != 'pending') return;
      _tutorialConsumed = true;
      await _store.write(_tutorialKey, 'consumed');
      if (allowedAtEntry) {
        await _funnel(FacebookAppEvents.eventNameCompletedTutorial);
      }
    } catch (error, stack) {
      appTalker.error('Meta tutorial completion failed', error, stack);
    } finally {
      _tutorialConsuming = false;
    }
  }

  Future<void> viewPaywall() =>
      _funnel(FacebookAppEvents.eventNameViewedContent);

  Future<void> initiateCheckout(StoreProductId productId) => _funnel(
    FacebookAppEvents.eventNameInitiatedCheckout,
    parameters: {FacebookAppEvents.paramNameContentId: productId.wireValue},
  );

  Future<void> _funnel(String name, {Map<String, dynamic>? parameters}) =>
      _report('Meta', () async {
        final meta = _consent.meta;
        await meta.logEvent(name: name, parameters: parameters);
        if (_consent.metaMeasurementAllowed) await meta.flush();
      }, allowed: _consent.metaMeasurementAllowed);

  bool get _canReportConversion =>
      _consent.metaMeasurementAllowed || _consent.advertisingAllowed;

  Future<void> registration(String method) => _report('Meta', () async {
    final meta = _consent.meta;
    await meta.logCompletedRegistration(registrationMethod: method);
    if (_consent.metaMeasurementAllowed) await meta.flush();
  }, allowed: _consent.metaMeasurementAllowed);

  Future<void> trial({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
  }) => _send(
    environment: environment,
    eventId: eventId,
    productId: productId,
    isTrial: true,
  );

  Future<void> sandboxPurchase({
    required String eventId,
    required String productId,
  }) => _send(
    environment: VerifiedPurchaseEnvironment.sandbox,
    eventId: eventId,
    productId: productId,
    isTrial: false,
  );

  Future<void> purchase({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
    required double amount,
    required String currency,
  }) async {
    if (environment != VerifiedPurchaseEnvironment.production ||
        !amount.isFinite ||
        amount <= 0 ||
        !RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
      return;
    }
    await _send(
      environment: environment,
      eventId: eventId,
      productId: productId,
      isTrial: false,
      amount: amount,
      currency: currency,
    );
  }

  Future<void> _send({
    required VerifiedPurchaseEnvironment environment,
    required String eventId,
    required String productId,
    required bool isTrial,
    double? amount,
    String? currency,
  }) async {
    if (environment == VerifiedPurchaseEnvironment.unknown ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(eventId) ||
        !_canReportConversion ||
        !_claimed.add(eventId)) {
      return;
    }
    final sandbox = environment == VerifiedPurchaseEnvironment.sandbox;
    final name = sandbox
        ? (isTrial ? 'StartTrialSandbox' : 'PurchaseSandbox')
        : (isTrial ? 'StartTrial' : 'Purchase');
    try {
      final key = 'ads.conversion.v1.$eventId';
      if (await _store.read(key) != null || !_canReportConversion) {
        return;
      }
      await _store.write(key, 'claimed');
    } catch (error, stack) {
      appTalker.error('Could not claim ad conversion', error, stack);
      return;
    }
    if (!_canReportConversion) return;
    await Future.wait([
      _meta(eventId, productId, isTrial, sandbox, name, amount, currency),
      _report(
        'TikTok',
        () => _tiktok.track(name, eventId, {
          'content_id': productId,
          if (!sandbox) 'value': ?amount,
          if (!sandbox) 'currency': ?currency,
        }),
        allowed: _consent.advertisingAllowed,
      ),
    ]);
  }

  Future<void> _meta(
    String eventId,
    String productId,
    bool trial,
    bool sandbox,
    String name,
    double? amount,
    String? currency,
  ) => _report('Meta', () async {
    final meta = _consent.meta;
    if (sandbox) {
      await meta.logEvent(
        name: name,
        parameters: {
          FacebookAppEvents.paramNameContentId: productId,
          FacebookAppEvents.paramNameOrderId: eventId,
        },
      );
    } else if (trial) {
      await meta.logStartTrial(
        orderId: eventId,
        parameters: {FacebookAppEvents.paramNameContentId: productId},
      );
    } else {
      await meta.logPurchase(
        amount: amount!,
        currency: currency!,
        parameters: {
          FacebookAppEvents.paramNameContentId: productId,
          FacebookAppEvents.paramNameOrderId: eventId,
        },
      );
    }
    if (_consent.metaMeasurementAllowed) await meta.flush();
  }, allowed: _consent.metaMeasurementAllowed);

  Future<void> _report(
    String vendor,
    Future<void> Function() send, {
    required bool allowed,
  }) async {
    if (!allowed) return;
    try {
      await send();
    } catch (error, stack) {
      appTalker.error('$vendor conversion failed', error, stack);
    }
  }
}
