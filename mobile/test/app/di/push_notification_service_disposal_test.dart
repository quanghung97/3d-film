import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

/// The push transport holds FCM subscriptions on Firebase's static streams, so
/// a container teardown that forgot to dispose it would leak a listener still
/// handling pushes for a service nobody owns any more.
void main() {
  test('resetting the container invokes the transport teardown', () async {
    final service = _SpyPushNotificationService();
    // Registered with the same dispose wiring the generator emits for
    // `@lazySingleton` + `@disposeMethod`, to prove the container actually
    // calls it rather than merely accepting it.
    sl.registerLazySingleton<PushNotificationService>(
      () => service,
      dispose: (instance) => instance.dispose(),
    );
    // Resolve it first: GetIt only disposes a lazy singleton it instantiated.
    expect(sl<PushNotificationService>(), same(service));

    await sl.reset();

    expect(service.disposeCalls, 1);
  });

  test('the generated DI config registers that teardown', () {
    // The annotation is what makes the reset above reach production code, so
    // losing `@disposeMethod` must fail here rather than silently leak.
    final config = File('lib/app/di/injection.config.dart').readAsStringSync();
    final registration = RegExp(
      r'lazySingleton<_i\d+\.PushNotificationService>\((.*?)\n    \);',
      dotAll: true,
    ).firstMatch(config);

    expect(registration, isNotNull, reason: 'transport is not registered');
    expect(registration!.group(1), contains('dispose:'));
  });
}

final class _SpyPushNotificationService extends PushNotificationService {
  _SpyPushNotificationService()
    : super(_UnusedMessaging(), _UnusedNotificationRepository());

  int disposeCalls = 0;

  @override
  Future<void> dispose() async {
    disposeCalls++;
    await super.dispose();
  }

  @override
  DevicePlatform? resolvePlatform() => DevicePlatform.android;
}

final class _UnusedMessaging implements FirebaseMessaging {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _UnusedNotificationRepository implements INotificationRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
