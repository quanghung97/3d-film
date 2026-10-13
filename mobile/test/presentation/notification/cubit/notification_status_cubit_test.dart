import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/presentation/notification/cubit/notification_status_cubit.dart';

void main() {
  test('loads the current notification permission state', () async {
    final manager = _FakeNotificationPermissionManager(
      NotificationPermissionState.authorized,
    );
    final repository = _FakeNotificationRepository(enabled: true);
    final cubit = NotificationStatusCubit(manager, repository);
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state.status, NotificationPermissionState.authorized);
    expect(cubit.state.isEnabled, isTrue);
    expect(cubit.state.showSettingsPrompt, isFalse);
  });

  test('requests permission and asks for settings after a denial', () async {
    final manager = _FakeNotificationPermissionManager(
      NotificationPermissionState.denied,
    );
    final cubit = NotificationStatusCubit(
      manager,
      _FakeNotificationRepository(enabled: true),
    );
    addTearDown(cubit.close);

    await cubit.toggle(true);

    expect(manager.requestCalls, 1);
    expect(cubit.state.status, NotificationPermissionState.denied);
    expect(cubit.state.showSettingsPrompt, isTrue);
  });

  test('refreshes after returning from system settings', () async {
    final manager = _FakeNotificationPermissionManager(
      NotificationPermissionState.denied,
    );
    final repository = _FakeNotificationRepository(enabled: true);
    final cubit = NotificationStatusCubit(manager, repository);
    addTearDown(cubit.close);

    await cubit.load();
    manager.status = NotificationPermissionState.authorized;
    await cubit.refresh();

    expect(manager.readCalls, 2);
    expect(cubit.state.status, NotificationPermissionState.authorized);
    expect(cubit.state.isEnabled, isTrue);
  });

  test('is not loaded until the first read completes', () async {
    final cubit = NotificationStatusCubit(
      _FakeNotificationPermissionManager(
        NotificationPermissionState.authorized,
      ),
      _FakeNotificationRepository(enabled: true),
    );
    addTearDown(cubit.close);

    expect(cubit.state.hasLoaded, isFalse);
    await cubit.load();
    expect(cubit.state.hasLoaded, isTrue);
  });

  test('a background refresh with nothing changed emits nothing', () async {
    final cubit = NotificationStatusCubit(
      _FakeNotificationPermissionManager(
        NotificationPermissionState.authorized,
      ),
      _FakeNotificationRepository(enabled: true),
    );
    addTearDown(cubit.close);
    await cubit.load();

    final emitted = <NotificationStatusState>[];
    final subscription = cubit.stream.listen(emitted.add);
    addTearDown(subscription.cancel);
    await cubit.refresh();
    await Future<void>.delayed(Duration.zero);

    expect(emitted, isEmpty);
  });

  test(
    'a background refresh emits only the changed value, never loading',
    () async {
      final manager = _FakeNotificationPermissionManager(
        NotificationPermissionState.authorized,
      );
      final cubit = NotificationStatusCubit(
        manager,
        _FakeNotificationRepository(enabled: true),
      );
      addTearDown(cubit.close);
      await cubit.load();

      final emitted = <NotificationStatusState>[];
      final subscription = cubit.stream.listen(emitted.add);
      addTearDown(subscription.cancel);
      manager.status = NotificationPermissionState.denied;
      await cubit.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(emitted, hasLength(1));
      expect(emitted.single.status, NotificationPermissionState.denied);
      expect(emitted.single.isLoading, isFalse);
    },
  );

  test('turning off only disables the account preference', () async {
    final manager = _FakeNotificationPermissionManager(
      NotificationPermissionState.authorized,
    );
    final repository = _FakeNotificationRepository(enabled: true);
    final cubit = NotificationStatusCubit(manager, repository);
    addTearDown(cubit.close);

    await cubit.load();
    await cubit.toggle(false);

    expect(repository.setCalls, [false]);
    expect(manager.openSettingsCalls, 0);
    expect(manager.requestCalls, 0);
    expect(cubit.state.isEnabled, isFalse);
  });

  test(
    'turning on re-enables app delivery when OS permission is granted',
    () async {
      final manager = _FakeNotificationPermissionManager(
        NotificationPermissionState.authorized,
      );
      final repository = _FakeNotificationRepository(enabled: false);
      final cubit = NotificationStatusCubit(manager, repository);
      addTearDown(cubit.close);

      await cubit.load();
      await cubit.toggle(true);

      expect(repository.setCalls, [true]);
      expect(manager.requestCalls, 0);
      expect(cubit.state.isEnabled, isTrue);
    },
  );
}

final class _FakeNotificationPermissionManager
    implements INotificationPermissionManager {
  _FakeNotificationPermissionManager(this.status);

  NotificationPermissionState status;
  int readCalls = 0;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<NotificationPermissionState> getNotificationPermission() async {
    readCalls++;
    return status;
  }

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async {
    requestCalls++;
    return status;
  }

  @override
  Future<void> openNotificationSettings() async => openSettingsCalls++;
}

final class _FakeNotificationRepository implements INotificationRepository {
  @override
  Future<NotificationEntity> getNotification(String notificationId) =>
      throw UnimplementedError();

  _FakeNotificationRepository({required this.enabled});

  bool enabled;
  final List<bool> setCalls = <bool>[];

  @override
  Future<bool> getPushNotificationsEnabled() async => enabled;

  @override
  Future<bool> setPushNotificationsEnabled(bool value) async {
    setCalls.add(value);
    return enabled = value;
  }

  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = 20,
  }) async =>
      const NotificationPageEntity(notifications: [], hasNextPage: false);

  @override
  Future<void> markRead(String notificationId) async {}

  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async {}

  @override
  Future<void> unregisterDeviceToken(String token) async {}
}
