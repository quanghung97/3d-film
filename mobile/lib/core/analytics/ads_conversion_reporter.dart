import 'dart:convert';

import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/analytics/tiktok_ads_events.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:crypto/crypto.dart';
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

  bool get _canReportConversion =>
      _consent.metaMeasurementAllowed || _consent.advertisingAllowed;

  Future<void> registration(String method) => _report('Meta', () async {
    final meta = _consent.meta;
    await meta.logCompletedRegistration(registrationMethod: method);
    if (_consent.metaMeasurementAllowed) await meta.flush();
  }, allowed: _consent.metaMeasurementAllowed);

  Future<void> trial({required String eventId, required String productId}) =>
      _send(eventId: eventId, productId: productId, isTrial: true);

  Future<void> purchase({
    required String store,
    required String transactionId,
    required String productId,
    required double amount,
    required String currency,
  }) async {
    if (transactionId.trim().isEmpty ||
        !amount.isFinite ||
        amount <= 0 ||
        !RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
      return;
    }
    final id = sha256
        .convert(utf8.encode('astara:purchase:$store:$transactionId'))
        .toString();
    await _send(
      eventId: id,
      productId: productId,
      isTrial: false,
      amount: amount,
      currency: currency,
    );
  }

  Future<void> _send({
    required String eventId,
    required String productId,
    required bool isTrial,
    double? amount,
    String? currency,
  }) async {
    if (!_canReportConversion || !_claimed.add(eventId)) return;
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
      _meta(eventId, productId, isTrial, amount, currency),
      _report(
        'TikTok',
        () => _tiktok.track(isTrial ? 'StartTrial' : 'Purchase', eventId, {
          'content_id': productId,
          'value': ?amount,
          'currency': ?currency,
        }),
        allowed: _consent.advertisingAllowed,
      ),
    ]);
  }

  Future<void> _meta(
    String eventId,
    String productId,
    bool trial,
    double? amount,
    String? currency,
  ) => _report('Meta', () async {
    final meta = _consent.meta;
    if (trial) {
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
