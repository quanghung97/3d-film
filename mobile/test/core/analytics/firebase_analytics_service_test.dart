import 'package:firebase_core/firebase_core.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
// Firebase's bundled platform test APIs; no added runtime dependency.
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_analytics_platform_interface/src/pigeon/messages.pigeon.dart'
    show FirebaseAnalyticsHostApi;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/analytics/ads_conversion_reporter.dart';
import 'package:astara/core/analytics/firebase_analytics_service.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_param.dart';
import 'package:astara/core/analytics/analytics_value.dart';
import 'package:astara/core/analytics/tiktok_ads_events.dart';
import 'package:astara/core/storage/secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  const channel = BasicMessageChannel<Object?>(
    'dev.flutter.pigeon.firebase_analytics_platform_interface.FirebaseAnalyticsHostApi.logEvent',
    FirebaseAnalyticsHostApi.pigeonChannelCodec,
  );
  const transactionChannel = BasicMessageChannel<Object?>(
    'dev.flutter.pigeon.firebase_analytics_platform_interface.FirebaseAnalyticsHostApi.logTransaction',
    FirebaseAnalyticsHostApi.pigeonChannelCodec,
  );
  final calls = <Object?>[];
  final transactions = <Object?>[];
  late _MemoryStore store;

  setUpAll(() async {
    await Firebase.initializeApp();
  });
  setUp(() {
    store = _MemoryStore();
    calls.clear();
    transactions.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(channel, (message) async {
          calls.add(message);
          return <Object?>[null];
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(transactionChannel, (
          message,
        ) async {
          transactions.add(message);
          return <Object?>[null];
        });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(transactionChannel, null);
  });

  test('only consented new registrations are mirrored to Meta', () async {
    const meta = MethodChannel(channelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final metaCalls = <MethodCall>[];
    messenger.setMockMethodCallHandler(meta, (call) async {
      metaCalls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(meta, null));
    for (final name in ['setConsent', 'setAnalyticsCollectionEnabled']) {
      final consentChannel = BasicMessageChannel<Object?>(
        'dev.flutter.pigeon.firebase_analytics_platform_interface.FirebaseAnalyticsHostApi.$name',
        FirebaseAnalyticsHostApi.pigeonChannelCodec,
      );
      messenger.setMockDecodedMessageHandler(
        consentChannel,
        (_) async => [null],
      );
      addTearDown(
        () => messenger.setMockDecodedMessageHandler(consentChannel, null),
      );
    }
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final consent = AdsConsentService(store);
    addTearDown(consent.dispose);
    await consent.setDecision(false);
    await consent.initialize();
    final service = FirebaseAnalyticsService(
      store,
      consent: consent,
      conversions: AdsConversionReporter(
        consent,
        TikTokAdsEvents(consent),
        store,
      ),
    );
    const params = {AnalyticsParam.method: AnalyticsValue.text('apple')};
    metaCalls.clear();
    await service.logEvent(AnalyticsEvent.signUp, parameters: params);
    expect(metaCalls, isEmpty);
    await consent.setDecision(true);
    expect(
      metaCalls
          .where((call) => call.method == 'setAutoLogAppEventsEnabled')
          .map((call) => call.arguments),
      [true],
    );
    metaCalls.clear();
    await service.logEvent(AnalyticsEvent.login, parameters: params);
    expect(metaCalls, isEmpty);
    await service.logEvent(AnalyticsEvent.signUp, parameters: params);

    expect(metaCalls.map((call) => call.method), ['logEvent', 'flush']);
    final eventArgs = metaCalls.first.arguments as Map<Object?, Object?>;
    expect(eventArgs['name'], FacebookAppEvents.eventNameCompletedRegistration);
    expect(eventArgs['parameters'], {
      FacebookAppEvents.paramNameRegistrationMethod: 'apple',
    });
    expect(calls, hasLength(2));
    metaCalls.clear();
    await consent.setDecision(false);
    expect(
      metaCalls
          .where((call) => call.method == 'setAutoLogAppEventsEnabled')
          .map((call) => call.arguments),
      [false],
    );
  });

  group('start_trial conversion dedupe at the Firebase SDK boundary', () {
    final eventId = 'a' * 64;
    Future<void> trial(FirebaseAnalyticsService service, {String? id}) =>
        service.logEvent(
          AnalyticsEvent.startTrial,
          parameters: {
            if (id != null) AnalyticsParam.eventId: AnalyticsValue.text(id),
            AnalyticsParam.productId: const AnalyticsValue.text(
              'com.geniport.astara.monthly',
            ),
            AnalyticsParam.plan: const AnalyticsValue.text('pro'),
            AnalyticsParam.trialEndsAt: const AnalyticsValue.text(
              '2026-12-06T00:00:00.000Z',
            ),
          },
        );

    test(
      'startup without a resolved grant sends no measurement or trial claim',
      () async {
        final consent = AdsConsentService(store);
        addTearDown(consent.dispose);
        final analytics = FirebaseAnalyticsService(store, consent: consent);
        await trial(analytics, id: eventId);
        await analytics.logScreenView(AnalyticsScreen.profile);
        expect(calls, isEmpty);
        expect(await store.read('analytics.start_trial.v1.$eventId'), isNull);
      },
    );

    test('concurrent callbacks enqueue one SDK conversion', () async {
      final service = FirebaseAnalyticsService(store);
      await Future.wait(List.generate(10, (_) => trial(service, id: eventId)));
      expect(calls, hasLength(1));
      expect(calls.single, [
        {
          'eventName': 'start_trial',
          'parameters': {
            'event_id': eventId,
            'product_id': 'com.geniport.astara.monthly',
            'plan': 'pro',
            'trial_ends_at': '2026-12-06T00:00:00.000Z',
          },
        },
      ]);
    });

    test(
      'recreating the analytics service retains the conversion marker',
      () async {
        await trial(FirebaseAnalyticsService(store), id: eventId);
        await trial(FirebaseAnalyticsService(store), id: eventId);
        expect(calls, hasLength(1));
      },
    );

    test('distinct trial identities each enqueue once', () async {
      final service = FirebaseAnalyticsService(store);
      await trial(service, id: eventId);
      await trial(service, id: 'b' * 64);
      expect(calls, hasLength(2));
    });

    test(
      'missing or malformed backend identity cannot enqueue a campaign conversion',
      () async {
        final service = FirebaseAnalyticsService(store);
        await trial(service);
        await trial(service, id: '');
        await trial(service, id: 'untrusted-id');
        expect(calls, isEmpty);
      },
    );

    test(
      'an ambiguous SDK failure does not retry and duplicate the conversion',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(channel, (message) async {
              calls.add(message);
              return <Object?>['unavailable', 'Analytics unavailable', null];
            });
        final service = FirebaseAnalyticsService(store);
        await trial(service, id: eventId);
        await trial(service, id: eventId);
        expect(calls, hasLength(1));
      },
    );

    for (final failure in ['read', 'write']) {
      test(
        'storage $failure failure suppresses conversion without blocking the caller',
        () async {
          store.failRead = failure == 'read';
          store.failWrite = failure == 'write';
          final service = FirebaseAnalyticsService(store);
          await expectLater(trial(service, id: eventId), completes);
          expect(calls, isEmpty);
          store.failRead = false;
          store.failWrite = false;
          await trial(service, id: eventId);
          expect(calls, hasLength(1));
        },
      );
    }
  });

  test(
    'StoreKit 2 uses the SDK transaction API without a purchase event',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      await FirebaseAnalyticsService(store).logAppStoreTransaction('123456789');

      expect(transactions, [
        ['123456789'],
      ]);
      expect(calls, isEmpty);
    },
  );

  test(
    'StoreKit 2 analytics failure completes without a revenue fallback',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(transactionChannel, (
            message,
          ) async {
            transactions.add(message);
            return <Object?>['unavailable', 'Analytics unavailable', null];
          });

      await expectLater(
        FirebaseAnalyticsService(store).logAppStoreTransaction('123456789'),
        completes,
      );
      expect(transactions, hasLength(1));
      expect(calls, isEmpty);
    },
  );

  test(
    'screen_view uses Firebase standard name and class parameters',
    () async {
      await FirebaseAnalyticsService(
        store,
      ).logScreenView(AnalyticsScreen.profile);
      expect(calls, [
        [
          {
            'eventName': 'screen_view',
            'parameters': {
              'screen_name': 'profile',
              'screen_class': 'ProfileScreen',
            },
          },
        ],
      ]);
    },
  );

  test('analytics SDK failure does not interrupt navigation', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(channel, (_) async {
          return <Object?>['unavailable', 'Analytics unavailable', null];
        });
    await expectLater(
      FirebaseAnalyticsService(store).logScreenView(AnalyticsScreen.home),
      completes,
    );
  });
}

final class _MemoryStore implements SecureStore {
  final values = <String, String>{};
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<String?> read(String key) async {
    if (failRead) throw StateError('read unavailable');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    if (failWrite) throw StateError('write unavailable');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}
