import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/analytics/apple_ads_attribution.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/ads/apis/apple_attribution_api.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
// Use the SDKs' bundled platform fakes without adding runtime dependencies.
// ignore: depend_on_referenced_packages
import 'package:firebase_analytics_platform_interface/src/pigeon/messages.pigeon.dart'
    show FirebaseAnalyticsHostApi;
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const native = MethodChannel('com.geniport.astara/apple_ads');
  const att = MethodChannel('app_tracking_transparency');
  late AdsConsentService consent;
  late LocalAuthSessionStore sessions;
  late Dio dio;
  late List<RequestOptions> requests;

  setUpAll(Firebase.initializeApp);
  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final oldPreferences = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      SharedPreferencesAsyncPlatform.instance = oldPreferences;
    });
    messenger.setMockMethodCallHandler(
      att,
      (_) async => TrackingStatus.denied.index,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(att, null));
    addTearDown(() => messenger.setMockMethodCallHandler(native, null));
    for (final name in ['setConsent', 'setAnalyticsCollectionEnabled']) {
      final channel = BasicMessageChannel<Object?>(
        'dev.flutter.pigeon.firebase_analytics_platform_interface.FirebaseAnalyticsHostApi.$name',
        FirebaseAnalyticsHostApi.pigeonChannelCodec,
      );
      messenger.setMockDecodedMessageHandler(channel, (_) async => [null]);
      addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));
    }
    final store = _MemoryStore();
    consent = AdsConsentService(store);
    sessions = LocalAuthSessionStore(store);
    addTearDown(consent.dispose);
    await consent.setDecision(false);
    await consent.initialize();
    requests = [];
    dio = Dio(BaseOptions(baseUrl: 'https://astara.invalid/api/v1'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response<void>(requestOptions: options, statusCode: 204),
          );
        },
      ),
    );
    addTearDown(dio.close);
  });

  AppleAdsAttribution service() =>
      AppleAdsAttribution(consent, sessions, AppleAttributionApi(dio));
  bool current() => true;

  test(
    'records one install with measurement consent even when ATT is denied',
    () async {
      var tokenReads = 0;
      messenger.setMockMethodCallHandler(native, (_) async {
        tokenReads++;
        return 'dGVzdC10b2tlbg==';
      });
      final attribution = service();
      await attribution.syncForSession(current);
      expect(tokenReads, 0);
      expect(requests, isEmpty);

      await consent.setDecision(true);
      expect(consent.advertisingAllowed, isFalse);
      await Future.wait(
        List.generate(2, (_) => attribution.syncForSession(current)),
      );
      await service().syncForSession(current);

      expect(tokenReads, 1);
      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/api/v1/ads/apple-attribution');
      expect(request.data, {
        'installationId': matches(RegExp(r'^[0-9a-f-]{36}$')),
        'attributionToken': 'dGVzdC10b2tlbg==',
      });
    },
  );

  test(
    'does not upload a token if the account changes while iOS reads it',
    () async {
      await consent.setDecision(true);
      final enteredNative = Completer<void>();
      final result = Completer<String>();
      messenger.setMockMethodCallHandler(native, (_) {
        enteredNative.complete();
        return result.future;
      });
      var sessionCurrent = true;
      final pending = service().syncForSession(() => sessionCurrent);
      await enteredNative.future;
      sessionCurrent = false;
      result.complete('dGVzdC10b2tlbg==');
      await pending;
      expect(requests, isEmpty);
    },
  );
}

final class _MemoryStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}
