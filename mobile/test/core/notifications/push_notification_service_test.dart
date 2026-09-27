import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/logging/app_talker.dart';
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
    final service = _service(token: 'tok-1', repository: _FailingRepository());

    await expectLater(service.registerCurrentToken(), completes);
  });

  test('a failed unregistration never escapes to the caller', () async {
    // The session is going away regardless; the server prunes the dead row.
    final service = _service(token: 'tok-1', repository: _FailingRepository());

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

  group('routing a tapped push', () {
    testWidgets('navigates to the destination named in the data payload', (
      tester,
    ) async {
      final router = _router();
      addTearDown(router.dispose);
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      ).routeFromMessage(
        const RemoteMessage(data: {'type': 'aha-moment-ready'}),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(_ahaKey), findsOneWidget);
    });

    testWidgets('does not stack duplicate deliveries while the route is open', (
      tester,
    ) async {
      final router = _router();
      addTearDown(router.dispose);
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );
      const message = RemoteMessage(data: {'type': 'aha-moment-ready'});
      service.routeFromMessage(message);
      service.routeFromMessage(message);
      await tester.pumpAndSettle();

      expect(find.byKey(_ahaKey), findsOneWidget);
    });

    testWidgets('stays put for a push whose type has no destination', (
      tester,
    ) async {
      final router = _router();
      addTearDown(router.dispose);
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      ).routeFromMessage(const RemoteMessage(data: {'type': 'vedic-tip'}));
      await tester.pumpAndSettle();

      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_ahaKey), findsNothing);
    });

    testWidgets('drops the link instead of crashing when no navigator exists', (
      tester,
    ) async {
      // A terminated-app launch resolves getInitialMessage before the
      // navigator mounts; that must not take the app down.
      _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      ).routeFromMessage(
        const RemoteMessage(data: {'type': 'aha-moment-ready'}),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('foregroundPushData', () {
    test(
      'publishes the data payload of a message received in foreground',
      () async {
        final service = _service(
          token: 'tok-1',
          repository: _RecordingRepository(),
        );
        final received = <Map<String, dynamic>>[];
        final sub = service.foregroundPushData.listen(received.add);

        service.handleForegroundMessage(
          const RemoteMessage(
            data: {'type': 'synastry-answered', 'turnId': 't1'},
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(received, [
          {'type': 'synastry-answered', 'turnId': 't1'},
        ]);
        await sub.cancel();
      },
    );

    test('supports more than one subscriber at once', () async {
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );
      final first = <Map<String, dynamic>>[];
      final second = <Map<String, dynamic>>[];
      final subs = [
        service.foregroundPushData.listen(first.add),
        service.foregroundPushData.listen(second.add),
      ];

      service.handleForegroundMessage(
        const RemoteMessage(data: {'type': 'ask-answered'}),
      );
      await Future<void>.delayed(Duration.zero);

      expect(first, hasLength(1));
      expect(second, hasLength(1));
      for (final sub in subs) {
        await sub.cancel();
      }
    });
  });

  group('push diagnostics', () {
    setUp(appTalker.cleanHistory);

    test('debug mode logs push payload, title, and identifier', () async {
      final service = _service(
        token: 'tok-1',
        repository: _RecordingRepository(),
      );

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

const _homeKey = ValueKey<String>('test.home');
const _ahaKey = ValueKey<String>('test.aha');

GoRouter _router() => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: Routes.home,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) =>
          const Scaffold(key: _homeKey, body: SizedBox.shrink()),
    ),
    GoRoute(
      path: Routes.ahaMoment,
      builder: (context, state) =>
          const Scaffold(key: _ahaKey, body: SizedBox.shrink()),
    ),
  ],
);

Widget _app(GoRouter router) => MaterialApp.router(routerConfig: router);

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
}) => _TestablePushNotificationService(
  _FakeMessaging(token: token),
  repository,
  debugDiagnostics: debugDiagnosticsEnabled,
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
