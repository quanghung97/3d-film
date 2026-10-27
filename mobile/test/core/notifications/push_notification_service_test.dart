import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/notifications/push_message.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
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

  for (final serverFails in [false, true]) {
    test(
      'deletes the native token when unregister fails=$serverFails',
      () async {
        final messaging = _FakeMessaging(token: 'tok-1');
        final service = _service(
          token: 'tok-1',
          messaging: messaging,
          repository: serverFails
              ? _FailingRepository()
              : _RecordingRepository(),
        );
        await service.unregisterCurrentToken();
        expect(messaging.tokenDeletions, 1);
      },
    );
  }

  test('deletes the native token even when reading it fails', () async {
    final messaging = _FakeMessaging(token: null)
      ..tokenError = Exception('offline');
    final service = _service(
      token: null,
      messaging: messaging,
      repository: _RecordingRepository(),
    );
    await service.unregisterCurrentToken();
    expect(messaging.tokenDeletions, 1);
  });

  test('a delayed token read cannot register after logout', () async {
    final token = Completer<String?>();
    final messaging = _FakeMessaging(token: 'tok-1')
      ..pendingToken = token.future;
    final repository = _RecordingRepository();
    final service = _service(
      token: 'tok-1',
      messaging: messaging,
      repository: repository,
    );
    final registering = service.registerCurrentToken();
    await Future<void>.delayed(Duration.zero);
    final unregistering = service.unregisterCurrentToken();
    token.complete('tok-1');
    await Future.wait([registering, unregistering]);
    expect(repository.registered, isEmpty);
    expect(messaging.tokenDeletions, 1);
  });

  test('new account registration waits for native token deletion', () async {
    final deleted = Completer<void>();
    final messaging = _FakeMessaging(token: 'tok-1')
      ..pendingDeletion = deleted.future;
    final repository = _RecordingRepository();
    final service = _service(
      token: 'tok-1',
      messaging: messaging,
      repository: repository,
    );
    final unregistering = service.unregisterCurrentToken();
    await Future<void>.delayed(Duration.zero);
    final registering = service.registerCurrentToken();
    await Future<void>.delayed(Duration.zero);
    expect(repository.registered, isEmpty);
    deleted.complete();
    await Future.wait([unregistering, registering]);
    expect(repository.registered, ['tok-1']);
  });

  test('native deletion failure does not block teardown', () async {
    final messaging = _FakeMessaging(token: 'tok-1')
      ..deletionError = Exception('native offline');
    final repository = _RecordingRepository();
    final service = _service(
      token: 'tok-1',
      messaging: messaging,
      repository: repository,
    );
    await expectLater(service.unregisterCurrentToken(), completes);
    expect(repository.unregistered, ['tok-1']);
    expect(messaging.tokenDeletions, 1);
  });

  test('a failed registration never escapes to the caller', () async {
    // Push is best effort: a backend fault must not break sign-in.
    final service = _service(token: 'tok-1', repository: _FailingRepository());

    await expectLater(service.registerCurrentToken(), completes);
  });

  test('a failed unregistration never escapes to the caller', () async {
    // The session is going away regardless; the server prunes the dead row.
    final service = _service(token: 'tok-1', repository: _FailingRepository());

    await expectLater(service.unregisterCurrentToken(), completes);
  });

  test('cancelled token registration and unregistration stay silent', () async {
    appTalker.cleanHistory();
    final service = _service(
      token: 'tok-1',
      repository: _CancelledRepository(),
    );

    await service.registerCurrentToken();
    await service.unregisterCurrentToken();

    expect(appTalker.history, isEmpty);
  });

  test('sends nothing when the platform has no FCM token', () async {
    final repository = _RecordingRepository();
    final service = _service(token: null, repository: repository);

    await service.registerCurrentToken();
    await service.unregisterCurrentToken();

    expect(repository.registered, isEmpty);
    expect(repository.unregistered, isEmpty);
  });

  group('init', () {
    test('subscribes to FCM exactly once across repeated calls', () async {
      // A second set of listeners would deliver every push twice, so a
      // duplicate bootstrap must be a no-op.
      final messaging = _FakeMessaging(token: 'tok-1');
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
        messaging: messaging,
      );
      addTearDown(service.dispose);

      await service.init();
      await service.init();

      expect(messaging.tokenRefreshListeners, 1);
      expect(messaging.permissionRequests, 1);
      expect(messaging.initialMessageReads, 1);
    });

    test('routes one launch tap per bootstrap, not one per call', () async {
      final messaging = _FakeMessaging(
        token: 'tok-1',
        initialMessage: const RemoteMessage(
          messageId: 'launch-1',
          data: {'type': 'aha-moment-ready'},
        ),
      );
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
        messaging: messaging,
      );
      addTearDown(service.dispose);
      final opened = <PushMessage>[];
      final sub = service.openedMessages.listen(opened.add);
      addTearDown(sub.cancel);

      await service.init();
      await service.init();
      await Future<void>.delayed(Duration.zero);

      expect(opened.map((push) => push.messageId), ['launch-1']);
    });
  });

  group('dispose', () {
    test('cancels the FCM subscriptions and closes both streams', () async {
      final messaging = _FakeMessaging(token: 'tok-1');
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
        messaging: messaging,
      );
      await service.init();

      await service.dispose();

      expect(messaging.tokenRefreshCancellations, 1);
      await expectLater(service.foregroundMessages, emitsDone);
      await expectLater(service.openedMessages, emitsDone);
    });
  });

  group('foregroundMessages', () {
    test('publishes the payload and copy of a foregrounded push', () async {
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );
      addTearDown(service.dispose);
      final received = <PushMessage>[];
      final sub = service.foregroundMessages.listen(received.add);
      addTearDown(sub.cancel);

      service.handleForegroundMessage(
        const RemoteMessage(
          messageId: 'message-1',
          data: {'type': 'synastry-answered', 'turnId': 't1'},
          notification: RemoteNotification(
            title: 'A new answer',
            body: 'Open it',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(received, hasLength(1));
      final push = received.single;
      expect(push.data, {'type': 'synastry-answered', 'turnId': 't1'});
      expect(push.messageId, 'message-1');
      expect(push.title, 'A new answer');
      expect(push.body, 'Open it');
    });

    test('supports more than one subscriber at once', () async {
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );
      addTearDown(service.dispose);
      final first = <PushMessage>[];
      final second = <PushMessage>[];
      final subs = [
        service.foregroundMessages.listen(first.add),
        service.foregroundMessages.listen(second.add),
      ];
      addTearDown(() => Future.wait(subs.map((sub) => sub.cancel())));

      service.handleForegroundMessage(
        const RemoteMessage(data: {'type': 'ask-answered'}),
      );
      await Future<void>.delayed(Duration.zero);

      expect(first, hasLength(1));
      expect(second, hasLength(1));
    });

    test('never publishes a foregrounded push as a tap', () async {
      // A push arriving while the app is open must not navigate on its own.
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );
      addTearDown(service.dispose);
      final opened = <PushMessage>[];
      final sub = service.openedMessages.listen(opened.add);
      addTearDown(sub.cancel);

      service.handleForegroundMessage(
        const RemoteMessage(data: {'type': 'aha-moment-ready'}),
      );
      await Future<void>.delayed(Duration.zero);

      expect(opened, isEmpty);
    });
  });

  group('openedMessages', () {
    test('buffers a tap that arrives before the app is listening', () async {
      // A cold-start tap resolves during init(), before the app composes its
      // coordinator; dropping it would lose the deep link entirely.
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );
      addTearDown(service.dispose);

      service.handleOpenedMessage(
        const RemoteMessage(
          messageId: 'launch-1',
          data: {'type': 'aha-moment-ready'},
        ),
      );

      final opened = <PushMessage>[];
      final sub = service.openedMessages.listen(opened.add);
      addTearDown(sub.cancel);
      await Future<void>.delayed(Duration.zero);

      expect(opened.map((push) => push.messageId), ['launch-1']);
    });
  });

  group('push diagnostics', () {
    setUp(appTalker.cleanHistory);

    test('debug mode logs push payload, title, and identifier', () async {
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );
      addTearDown(service.dispose);

      service.handleForegroundMessage(
        const RemoteMessage(
          messageId: 'message-1',
          data: {'type': 'synastry-answered', 'turnId': 'turn-1'},
          notification: RemoteNotification(title: 'A new answer'),
        ),
      );

      final diagnostic = appTalker.history.last.message;
      expect(diagnostic, contains('synastry-answered'));
      expect(diagnostic, contains('A new answer'));
      expect(diagnostic, contains('message-1'));
    });

    test('non-debug mode emits no push diagnostics', () async {
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
        debugDiagnosticsEnabled: false,
      );
      addTearDown(service.dispose);

      service.handleForegroundMessage(
        const RemoteMessage(
          messageId: 'message-1',
          data: {'type': 'synastry-answered', 'turnId': 'turn-1'},
          notification: RemoteNotification(title: 'A new answer'),
        ),
      );

      expect(appTalker.history, isEmpty);
    });
  });
}

/// The real service with a pinned platform: under `flutter test` the host is
/// macOS, where DevicePlatform.current() is null and registration no-ops.
final class _TestablePushNotificationService extends PushNotificationService {
  _TestablePushNotificationService(
    super.messaging,
    super.repository, {
    required this.debugDiagnostics,
  });

  final bool debugDiagnostics;

  @override
  bool get debugDiagnosticsEnabled => debugDiagnostics;

  @override
  DevicePlatform? resolvePlatform() => DevicePlatform.android;
}

PushNotificationService _service({
  required String? token,
  required INotificationRepository repository,
  bool debugDiagnosticsEnabled = true,
  _FakeMessaging? messaging,
}) => _TestablePushNotificationService(
  messaging ?? _FakeMessaging(token: token),
  repository,
  debugDiagnostics: debugDiagnosticsEnabled,
);

final class _FakeMessaging implements FirebaseMessaging {
  _FakeMessaging({required this.token, this.initialMessage});

  final String? token;
  final RemoteMessage? initialMessage;

  int tokenRefreshListeners = 0;
  int tokenRefreshCancellations = 0;
  int permissionRequests = 0;
  int initialMessageReads = 0;
  int tokenDeletions = 0;
  Future<String?>? pendingToken;
  Future<void>? pendingDeletion;
  Exception? tokenError;
  Exception? deletionError;

  @override
  Future<void> deleteToken() async {
    tokenDeletions++;
    if (deletionError != null) throw deletionError!;
    await pendingDeletion;
  }

  @override
  Future<String?> getToken({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async {
    if (tokenError != null) throw tokenError!;
    return pendingToken == null ? token : await pendingToken!;
  }

  @override
  Stream<String> get onTokenRefresh {
    late final StreamController<String> controller;
    controller = StreamController<String>(
      onListen: () => tokenRefreshListeners++,
      onCancel: () {
        tokenRefreshCancellations++;
        return controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<RemoteMessage?> getInitialMessage() async {
    initialMessageReads++;
    return initialMessage;
  }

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
  }) async {
    permissionRequests++;
    return const NotificationSettings(
      alert: AppleNotificationSetting.enabled,
      announcement: AppleNotificationSetting.disabled,
      authorizationStatus: AuthorizationStatus.authorized,
      badge: AppleNotificationSetting.enabled,
      carPlay: AppleNotificationSetting.disabled,
      lockScreen: AppleNotificationSetting.enabled,
      notificationCenter: AppleNotificationSetting.enabled,
      showPreviews: AppleShowPreviewSetting.always,
      timeSensitive: AppleNotificationSetting.disabled,
      criticalAlert: AppleNotificationSetting.disabled,
      sound: AppleNotificationSetting.enabled,
      providesAppNotificationSettings: AppleNotificationSetting.disabled,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _RecordingRepository implements INotificationRepository {
  @override
  Future<NotificationEntity> getNotification(String notificationId) =>
      throw UnimplementedError();

  final registered = <String>[];
  final unregistered = <String>[];

  @override
  Future<bool> getPushNotificationsEnabled() async => true;

  @override
  Future<bool> setPushNotificationsEnabled(bool enabled) async => enabled;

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
  }) async =>
      const NotificationPageEntity(notifications: [], hasNextPage: false);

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

final class _CancelledRepository extends _RecordingRepository {
  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async => throw const AppFailure(AppFailureReason.cancelled);

  @override
  Future<void> unregisterDeviceToken(String token) async =>
      throw const AppFailure(AppFailureReason.cancelled);
}
