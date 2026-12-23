import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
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
import 'package:in_app_purchase/in_app_purchase.dart';
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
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

  test(
    'Meta SKAN funnel is nonfinancial, consented and only completes a new tutorial on main entry',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const meta = MethodChannel(channelName);
      const att = MethodChannel('app_tracking_transparency');
      final metaCalls = <MethodCall>[];
      messenger.setMockMethodCallHandler(meta, (call) async {
        metaCalls.add(call);
        return null;
      });
      messenger.setMockMethodCallHandler(
        att,
        (_) async => TrackingStatus.denied.index,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(meta, null));
      addTearDown(() => messenger.setMockMethodCallHandler(att, null));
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
      final consent = AdsConsentService(store);
      addTearDown(consent.dispose);
      await consent.setDecision(false);
      await consent.initialize();
      await consent.setDecision(true);
      expect(consent.advertisingAllowed, isFalse);
      expect(consent.metaMeasurementAllowed, isTrue);
      final reporter = AdsConversionReporter(
        consent,
        TikTokAdsEvents(consent),
        store,
      );
      final sdk = FirebaseAnalyticsService(
        store,
        consent: consent,
        conversions: reporter,
      );
      metaCalls.clear();
      await sdk.logScreenView(AnalyticsScreen.chart);
      expect(
        metaCalls,
        isEmpty,
        reason: 'existing user has no pending tutorial',
      );
      await sdk.markTutorialPending();
      await sdk.logScreenView(AnalyticsScreen.onboarding);
      expect(
        metaCalls,
        isEmpty,
        reason: 'tutorial is not finished until main entry',
      );
      await sdk.logScreenView(AnalyticsScreen.chart);
      await sdk.logScreenView(AnalyticsScreen.home);
      final recreated = FirebaseAnalyticsService(
        store,
        consent: consent,
        conversions: AdsConversionReporter(
          consent,
          TikTokAdsEvents(consent),
          store,
        ),
      );
      await recreated.markTutorialPending();
      await recreated.logScreenView(AnalyticsScreen.chart);
      await sdk.logEvent(
        AnalyticsEvent.paywallView,
        parameters: {
          AnalyticsParam.reason: const AnalyticsValue.text('onboarding'),
        },
      );
      await sdk.logCheckoutInitiated(StoreProductId.monthly);
      expect(metaCalls.map((call) => call.method), [
        'logEvent',
        'flush',
        'logEvent',
        'flush',
        'logEvent',
        'flush',
      ]);
      expect(
        metaCalls
            .where((call) => call.method == 'logEvent')
            .map((call) => call.arguments),
        [
          {'name': FacebookAppEvents.eventNameCompletedTutorial},
          {'name': FacebookAppEvents.eventNameViewedContent},
          {
            'name': FacebookAppEvents.eventNameInitiatedCheckout,
            'parameters': {
              FacebookAppEvents.paramNameContentId:
                  StoreProductId.monthly.wireValue,
            },
          },
        ],
      );
      await consent.setDecision(false);
      metaCalls.clear();
      await sdk.logEvent(AnalyticsEvent.paywallView);
      await sdk.logCheckoutInitiated(StoreProductId.annual);
      expect(metaCalls, isEmpty);

      final deniedStore = _MemoryStore();
      final deniedConsent = AdsConsentService(deniedStore);
      addTearDown(deniedConsent.dispose);
      await deniedConsent.setDecision(false);
      await deniedConsent.initialize();
      final deniedSdk = FirebaseAnalyticsService(
        deniedStore,
        consent: deniedConsent,
        conversions: AdsConversionReporter(
          deniedConsent,
          TikTokAdsEvents(deniedConsent),
          deniedStore,
        ),
      );
      await deniedSdk.markTutorialPending();
      await deniedSdk.logScreenView(AnalyticsScreen.chart);
      await deniedConsent.setDecision(true);
      metaCalls.clear();
      await deniedSdk.logScreenView(AnalyticsScreen.chart);
      expect(
        metaCalls,
        isEmpty,
        reason: 'a denied tutorial occurrence cannot replay after consent',
      );
    },
  );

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
      [false],
    );
    expect(
      metaCalls.where((call) => call.method == 'setSKAdNetworkReportEnabled'),
      isEmpty,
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

  test(
    'iOS permits Meta SKAN with ATT denied but keeps advertiser ID and TikTok off',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const meta = MethodChannel(channelName);
      const att = MethodChannel('app_tracking_transparency');
      const tiktokChannel = MethodChannel('com.geniport.astara/tiktok_ads');
      final metaCalls = <MethodCall>[];
      final tiktokCalls = <MethodCall>[];
      final firebaseConsent = <Object?>[];
      Iterable<dynamic> argumentsFor(String method) => metaCalls
          .where((call) => call.method == method)
          .map((call) => call.arguments);
      messenger.setMockMethodCallHandler(meta, (call) async {
        metaCalls.add(call);
        return null;
      });
      messenger.setMockMethodCallHandler(tiktokChannel, (call) async {
        tiktokCalls.add(call);
        return true;
      });
      var trackingStatus = TrackingStatus.denied;
      messenger.setMockMethodCallHandler(
        att,
        (_) async => trackingStatus.index,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(meta, null));
      addTearDown(() => messenger.setMockMethodCallHandler(att, null));
      addTearDown(
        () => messenger.setMockMethodCallHandler(tiktokChannel, null),
      );
      for (final name in ['setConsent', 'setAnalyticsCollectionEnabled']) {
        final consentChannel = BasicMessageChannel<Object?>(
          'dev.flutter.pigeon.firebase_analytics_platform_interface.FirebaseAnalyticsHostApi.$name',
          FirebaseAnalyticsHostApi.pigeonChannelCodec,
        );
        messenger.setMockDecodedMessageHandler(consentChannel, (message) async {
          if (name == 'setConsent') firebaseConsent.add(message);
          return [null];
        });
        addTearDown(
          () => messenger.setMockDecodedMessageHandler(consentChannel, null),
        );
      }
      final loginOnly = AdsConsentService(_MemoryStore());
      addTearDown(loginOnly.dispose);
      await loginOnly.prepareFacebookLogin();
      expect(metaCalls.map((call) => call.method), [
        'initializeSdk',
        'setSKAdNetworkReportEnabled',
      ]);
      expect(metaCalls.last.arguments, false);
      metaCalls.clear();

      final consent = AdsConsentService(store);
      addTearDown(consent.dispose);
      final tiktok = TikTokAdsEvents(consent);
      final reporter = AdsConversionReporter(consent, tiktok, store);
      await consent.setDecision(false);
      await consent.initialize();
      expect(metaCalls, isEmpty);
      await consent.setDecision(true);
      expect(consent.analyticsAllowed, isTrue);
      expect(consent.advertisingAllowed, isFalse);
      expect(firebaseConsent.last, [
        {
          'analyticsStorageConsentGranted': true,
          'adStorageConsentGranted': false,
          'adUserDataConsentGranted': false,
          'adPersonalizationSignalsConsentGranted': false,
        },
      ]);
      expect(metaCalls.map((call) => call.method), contains('initializeSdk'));
      final skan = metaCalls.indexWhere(
        (call) =>
            call.method == 'setSKAdNetworkReportEnabled' &&
            call.arguments == true,
      );
      final idfa = metaCalls.indexWhere(
        (call) =>
            call.method == 'setAdvertiserIdCollectionEnabled' &&
            call.arguments == false,
      );
      final activation = metaCalls.indexWhere(
        (call) => call.method == 'activateApp',
      );
      expect(skan, greaterThanOrEqualTo(0));
      expect(idfa, greaterThanOrEqualTo(0));
      expect(activation, greaterThan(skan));
      expect(activation, greaterThan(idfa));
      expect(
        metaCalls.where(
          (call) =>
              call.method == 'setAdvertiserIdCollectionEnabled' &&
              call.arguments == true,
        ),
        isEmpty,
      );

      await tiktok.applyConsent();
      metaCalls.clear();
      await reporter.registration('apple');
      const productId = 'com.geniport.astara.monthly';
      final eventId = 'a' * 64;
      await reporter.trial(
        environment: VerifiedPurchaseEnvironment.production,
        eventId: eventId,
        productId: productId,
      );
      await reporter.trial(
        environment: VerifiedPurchaseEnvironment.production,
        eventId: eventId,
        productId: productId,
      );
      await reporter.purchase(
        environment: VerifiedPurchaseEnvironment.production,
        eventId: 'c' * 64,
        productId: productId,
        amount: 7.99,
        currency: 'USD',
      );
      expect(metaCalls.map((call) => call.method), [
        'logEvent',
        'flush',
        'logEvent',
        'flush',
        'logPurchase',
        'flush',
      ]);
      expect(
        (metaCalls[0].arguments as Map)['name'],
        FacebookAppEvents.eventNameCompletedRegistration,
      );
      expect(
        (metaCalls[2].arguments as Map)['name'],
        FacebookAppEvents.eventNameStartTrial,
      );
      expect((metaCalls[4].arguments as Map)['amount'], 7.99);
      expect(tiktokCalls, isEmpty);

      trackingStatus = TrackingStatus.authorized;
      metaCalls.clear();
      await consent.refresh();
      expect(consent.advertisingAllowed, isTrue);
      expect(argumentsFor('setAdvertiserIdCollectionEnabled'), [true]);
      expect(metaCalls.where((call) => call.method == 'activateApp'), isEmpty);
      await tiktok.applyConsent();
      metaCalls.clear();
      tiktokCalls.clear();
      calls.clear();
      final sdk = FirebaseAnalyticsService(
        store,
        consent: consent,
        conversions: reporter,
      );
      for (final (event, id, metaName) in [
        (AnalyticsEvent.purchaseSandbox, 'd' * 64, 'PurchaseSandbox'),
        (AnalyticsEvent.startTrialSandbox, 'e' * 64, 'StartTrialSandbox'),
      ]) {
        final parameters = {
          AnalyticsParam.eventId: AnalyticsValue.text(id),
          AnalyticsParam.productId: const AnalyticsValue.text(productId),
          AnalyticsParam.plan: const AnalyticsValue.text('pro'),
        };
        await sdk.logEvent(
          event,
          parameters: parameters,
          purchaseEnvironment: VerifiedPurchaseEnvironment.sandbox,
        );
        await sdk.logEvent(
          event,
          parameters: parameters,
          purchaseEnvironment: VerifiedPurchaseEnvironment.sandbox,
        );
        expect(calls.last, [
          {
            'eventName': event.wireName,
            'parameters': {
              'event_id': id,
              'product_id': productId,
              'plan': 'pro',
            },
          },
        ]);
        final custom =
            metaCalls.where((call) => call.method == 'logEvent').last.arguments
                as Map;
        expect(custom, {
          'name': metaName,
          'parameters': {
            FacebookAppEvents.paramNameContentId: productId,
            FacebookAppEvents.paramNameOrderId: id,
          },
        });
        if (TikTokAdsEvents.configured) {
          final track = tiktokCalls
              .where((call) => call.method == 'track')
              .last
              .arguments;
          expect(track, {
            'name': metaName,
            'eventId': id,
            'properties': {'content_id': productId},
          });
        }
      }
      expect(calls, hasLength(2));
      expect(metaCalls.map((call) => call.method), [
        'logEvent',
        'flush',
        'logEvent',
        'flush',
      ]);
      expect(
        tiktokCalls.where((call) => call.method == 'track'),
        hasLength(TikTokAdsEvents.configured ? 2 : 0),
      );
      await sdk.logPurchase(
        environment: VerifiedPurchaseEnvironment.sandbox,
        eventId: 'f' * 64,
        productId: productId,
        plan: 'pro',
        value: 7.99,
        currency: 'USD',
      );
      await sdk.logAppStoreTransaction(
        'test-transaction',
        environment: VerifiedPurchaseEnvironment.sandbox,
        eventId: 'f' * 64,
      );
      expect(calls, hasLength(2));
      expect(transactions, isEmpty);
      tiktokCalls.clear();
      trackingStatus = TrackingStatus.denied;
      metaCalls.clear();
      await consent.refresh();
      expect(consent.advertisingAllowed, isFalse);
      await tiktok.applyConsent();
      tiktokCalls.clear();
      expect(argumentsFor('setSKAdNetworkReportEnabled'), [true]);
      expect(argumentsFor('setAdvertiserIdCollectionEnabled'), [false]);
      expect(metaCalls.where((call) => call.method == 'activateApp'), isEmpty);
      metaCalls.clear();
      await consent.setDecision(false);
      expect(argumentsFor('setSKAdNetworkReportEnabled'), [false]);
      expect(metaCalls.where((call) => call.method == 'activateApp'), isEmpty);
      metaCalls.clear();
      await reporter.registration('apple');
      await reporter.trial(
        environment: VerifiedPurchaseEnvironment.production,
        eventId: 'b' * 64,
        productId: productId,
      );
      expect(metaCalls, isEmpty);
      expect(tiktokCalls, isEmpty);
    },
  );

  test('consent prompts only for a known mandatory storefront', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final _ = InAppPurchase.instance;
    final originalPlatform = InAppPurchasePlatform.instance;
    final storefront = _StorefrontPlatform();
    InAppPurchasePlatform.instance = storefront;
    addTearDown(() => InAppPurchasePlatform.instance = originalPlatform);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const meta = MethodChannel(channelName);
    messenger.setMockMethodCallHandler(meta, (_) async => null);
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
    for (final (country, required, allowed) in [
      ('DEU', true, false),
      ('GB', true, false),
      ('CHE', true, false),
      ('VN', false, true),
      ('USA', false, true),
      ('ZZZ', false, false),
    ]) {
      storefront.country = country;
      final consent = AdsConsentService(_MemoryStore());
      addTearDown(consent.dispose);
      await consent.initialize();
      expect(consent.needsPrompt, required, reason: country);
      expect(consent.claimPrompt(), required, reason: country);
      expect(consent.claimPrompt(), isFalse);
      expect(consent.analyticsAllowed, allowed, reason: country);
      expect(consent.metaMeasurementAllowed, allowed, reason: country);
    }
    for (final (resolvedCountry, required, allowed) in [
      ('DE', true, false),
      ('VN', false, true),
    ]) {
      storefront.country = null;
      final consent = AdsConsentService(_MemoryStore());
      addTearDown(consent.dispose);
      await consent.initialize();
      expect(consent.claimPrompt(), isFalse);
      expect(consent.analyticsAllowed, isFalse);
      expect(consent.metaMeasurementAllowed, isFalse);
      storefront.country = resolvedCountry;
      await consent.refresh();
      expect(consent.claimPrompt(), required, reason: resolvedCountry);
      expect(consent.analyticsAllowed, allowed, reason: resolvedCountry);
      expect(consent.metaMeasurementAllowed, allowed, reason: resolvedCountry);
    }
  });

  group('start_trial conversion dedupe at the Firebase SDK boundary', () {
    final eventId = 'a' * 64;
    Future<void> trial(FirebaseAnalyticsService service, {String? id}) =>
        service.logEvent(
          AnalyticsEvent.startTrial,
          purchaseEnvironment: VerifiedPurchaseEnvironment.production,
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

      await FirebaseAnalyticsService(store).logAppStoreTransaction(
        '123456789',
        environment: VerifiedPurchaseEnvironment.production,
        eventId: sha256
            .convert(utf8.encode('astara:purchase:apple:123456789'))
            .toString(),
      );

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
        FirebaseAnalyticsService(store).logAppStoreTransaction(
          '123456789',
          environment: VerifiedPurchaseEnvironment.production,
          eventId: sha256
              .convert(utf8.encode('astara:purchase:apple:123456789'))
              .toString(),
        ),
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

  test(
    'verified production revenue claims survive recreation and unknown environments stay closed',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final appleId = sha256
          .convert(utf8.encode('astara:purchase:apple:verified-transaction'))
          .toString();
      for (final environment in [
        VerifiedPurchaseEnvironment.sandbox,
        VerifiedPurchaseEnvironment.unknown,
        VerifiedPurchaseEnvironment.production,
        VerifiedPurchaseEnvironment.production,
      ]) {
        final service = FirebaseAnalyticsService(store);
        await service.logAppStoreTransaction(
          'verified-transaction',
          environment: environment,
          eventId: appleId,
        );
        await service.logPurchase(
          environment: environment,
          eventId: 'f' * 64,
          productId: 'com.geniport.astara.monthly',
          plan: 'pro',
          value: 9.99,
          currency: 'USD',
        );
      }
      expect(transactions, hasLength(1));
      expect(calls, hasLength(1));
      final event = (calls.single as List).single as Map;
      expect(event['eventName'], 'purchase');
      final params = event['parameters'] as Map;
      expect(params['value'], 9.99);
      expect(params['currency'], 'USD');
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

final class _StorefrontPlatform extends InAppPurchasePlatform {
  String? country;

  @override
  Future<String> countryCode() async =>
      country ?? (throw StateError('Storefront unavailable'));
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
