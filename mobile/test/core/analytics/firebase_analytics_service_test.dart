import 'package:firebase_core/firebase_core.dart';
// Firebase's bundled platform test APIs; no added runtime dependency.
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_analytics_platform_interface/src/pigeon/messages.pigeon.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/firebase_analytics_service.dart';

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

  setUpAll(() async {
    await Firebase.initializeApp();
  });
  setUp(() {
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
    'StoreKit 2 uses the SDK transaction API without a purchase event',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      await FirebaseAnalyticsService().logAppStoreTransaction('123456789');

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
        FirebaseAnalyticsService().logAppStoreTransaction('123456789'),
        completes,
      );
      expect(transactions, hasLength(1));
      expect(calls, isEmpty);
    },
  );

  test(
    'screen_view uses Firebase standard name and class parameters',
    () async {
      await FirebaseAnalyticsService().logScreenView(AnalyticsScreen.profile);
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
      FirebaseAnalyticsService().logScreenView(AnalyticsScreen.home),
      completes,
    );
  });
}
