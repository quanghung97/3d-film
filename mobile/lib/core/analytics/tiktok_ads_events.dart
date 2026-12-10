import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// The native SDK stays idle when absent, unconfigured, or not opted in.
@lazySingleton
final class TikTokAdsEvents {
  TikTokAdsEvents(this._consent);

  static const configured = bool.fromEnvironment('TIKTOK_ADS_ENABLED');
  static const _channel = MethodChannel('com.geniport.astara/tiktok_ads');
  static const _androidId = String.fromEnvironment('TIKTOK_ANDROID_APP_ID');
  static const _iosId = String.fromEnvironment('TIKTOK_IOS_APP_ID');
  static const _iosStoreId = String.fromEnvironment('TIKTOK_IOS_APP_STORE_ID');
  static const _androidToken = String.fromEnvironment(
    'TIKTOK_ANDROID_SDK_TOKEN',
  );
  static const _iosToken = String.fromEnvironment('TIKTOK_IOS_SDK_TOKEN');

  final AdsConsentService _consent;
  bool _initialized = false;
  bool _enabled = false;
  Future<void> _updates = Future<void>.value();

  bool get _allowed =>
      configured && _consent.decision == true && _consent.advertisingAllowed;

  void attach() => _consent.addListener(applyConsent);

  Future<void> applyConsent() => _updates = _updates.then((_) async {
    if (_enabled == _allowed && (_enabled || !_initialized)) return;
    try {
      if (_allowed && !_initialized) {
        final ios = defaultTargetPlatform == TargetPlatform.iOS;
        if (!ios && defaultTargetPlatform != TargetPlatform.android) return;
        final id = ios ? _iosId : _androidId;
        final token = ios ? _iosToken : _androidToken;
        if (id.isEmpty || token.isEmpty || (ios && _iosStoreId.isEmpty)) return;
        await _channel.invokeMethod<void>('initialize', {
          'appId': id,
          'sdkToken': token,
          if (ios) 'appStoreId': _iosStoreId,
        });
        _initialized = true;
      }
      if (_initialized) {
        _enabled =
            await _channel.invokeMethod<bool>('setTrackingEnabled', _allowed) ==
            true;
      }
    } catch (error, stack) {
      _enabled = false;
      appTalker.error('TikTok measurement consent update failed', error, stack);
    }
  });

  Future<void> track(
    String name,
    String eventId,
    Map<String, Object> properties,
  ) async {
    await _updates;
    if (!_enabled || !_allowed) return;
    await _channel.invokeMethod<void>('track', {
      'name': name,
      'eventId': eventId,
      'properties': properties,
    });
  }
}
