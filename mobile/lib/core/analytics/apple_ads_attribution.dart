import 'dart:async';

import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/network/token_interceptor.dart';
import 'package:astara/data/ads/apis/apple_attribution_api.dart';
import 'package:astara/data/ads/models/apple_attribution_request.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Sends Apple Ads attribution when the installation has measurement permission
/// and a current account. AdServices does not require ATT.
@lazySingleton
final class AppleAdsAttribution {
  AppleAdsAttribution(this._consent, this._sessions, this._api);

  static const _native = MethodChannel('com.geniport.astara/apple_ads');
  static const _idKey = 'ads.apple.installation.v1';
  static const _completedKey = 'ads.apple.attribution_complete.v1';
  final AdsConsentService _consent;
  final LocalAuthSessionStore _sessions;
  final AppleAttributionApi _api;
  late final _preferences = SharedPreferencesAsync();
  bool _running = false;
  bool _complete = false;

  // The auth bloc and consent notifier share this service's app lifetime.
  void attach(AuthBloc auth) {
    void sync() {
      final userId = auth.state.user?.id;
      if (userId == null) return;
      final revision = _sessions.sessionRevision;
      unawaited(
        syncForSession(
          () =>
              !auth.isEndingSession &&
              auth.state.user?.id == userId &&
              _sessions.sessionRevision == revision,
        ),
      );
    }

    _consent.addListener(sync);
    auth.stream.map((state) => state.user?.id).distinct().listen((_) => sync());
    sync();
  }

  Future<void> syncForSession(bool Function() isCurrent) async {
    bool allowed() => _consent.analyticsAllowed && isCurrent();
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.iOS ||
        _complete ||
        _running ||
        !allowed()) {
      return;
    }
    _running = true;
    try {
      _complete = await _preferences.getBool(_completedKey) ?? false;
      if (_complete || !allowed()) return;
      var id = await _preferences.getString(_idKey);
      if (id == null) {
        id = const Uuid().v4();
        await _preferences.setString(_idKey, id);
      }
      if (!allowed()) return;
      final token = await _native.invokeMethod<String>('attributionToken');
      if (token == null || token.isEmpty || !allowed()) return;
      await _api.record(
        AppleAttributionRequest(id, token),
        extras: {TokenInterceptor.requestCurrentKey: allowed},
      );
      _complete = true;
      await _preferences.setBool(_completedKey, true);
    } on Exception catch (error) {
      // The raw Dio exception can contain the Apple token in its request.
      appTalker.warning('Apple attribution unavailable (${error.runtimeType})');
      // Keep transient failures retryable on the next eligible resume.
    } finally {
      _running = false;
    }
  }
}
