import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

void main() {
  test('registers the current token against the signed-in user', () async {
    final repository = _RecordingRepository();
    final service = _service(token: 'tok-1', repository: repository);

    await service.registerCurrentToken();

    expect(repository.registered, ['tok-1']);
  });

  test('unregisters the current token when the session ends', () async {
    final repository = _RecordingRepository();
    final service = _service(token: 'tok-1', repository: repository);

    await service.unregisterCurrentToken();

    expect(repository.unregistered, ['tok-1']);
  });

  test('a failed registration never escapes to the caller', () async {
    // Push is best effort: a backend fault must not break sign-in.
    final service = _service(
      token: 'tok-1',
      repository: _FailingRepository(),
    );

    await expectLater(service.registerCurrentToken(), completes);
  });

  test('a failed unregistration never escapes to the caller', () async {
    // The session is going away regardless; the server prunes the dead row.
    final service = _service(
      token: 'tok-1',
      repository: _FailingRepository(),
    );

    await expectLater(service.unregisterCurrentToken(), completes);
  });

  test('sends nothing when the platform has no FCM token', () async {
    final repository = _RecordingRepository();
    final service = _service(token: null, repository: repository);

    await service.registerCurrentToken();
    await service.unregisterCurrentToken();

    expect(repository.registered, isEmpty);
    expect(repository.unregistered, isEmpty);
  });
}

/// The real service with a pinned platform: under `flutter test` the host is
/// macOS, where DevicePlatform.current() is null and registration no-ops.
final class _TestablePushNotificationService extends PushNotificationService {
  _TestablePushNotificationService(super.messaging, super.repository);

  @override
  DevicePlatform? resolvePlatform() => DevicePlatform.android;
}

PushNotificationService _service({
  required String? token,
  required INotificationRepository repository,
}) => _TestablePushNotificationService(
  _FakeMessaging(token: token),
  repository,
);

final class _FakeMessaging implements FirebaseMessaging {
  _FakeMessaging({required this.token});

  final String? token;

  @override
  Future<String?> getToken({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async => token;

  @override
  Stream<String> get onTokenRefresh => const Stream<String>.empty();

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _RecordingRepository implements INotificationRepository {
  final registered = <String>[];
  final unregistered = <String>[];

  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async {
    registered.add(token);
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    unregistered.add(token);
  }

  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) async => const NotificationPageEntity(
    notifications: [],
    hasNextPage: false,
  );

  @override
  Future<void> markRead(String notificationId) async {}
}

final class _FailingRepository extends _RecordingRepository {
  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async => throw Exception('backend down');

  @override
  Future<void> unregisterDeviceToken(String token) async =>
      throw Exception('backend down');
}
