import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/common/widgets/button/switch/app_switch.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/notification/entities/notification_permission_state.dart';
import 'package:astara/domain/notification/entities/device_platform.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_permission_manager.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/widgets/preferences_section.dart';
import 'package:astara/presentation/nav_profile/widgets/profile_extra_settings.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';

import '../../../support/test_auth_bloc.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('shows the current notification status in a switch tile', (
    tester,
  ) async {
    final manager = _FakeNotificationPermissionManager(
      NotificationPermissionState.authorized,
    );
    final cubit = NotificationStatusCubit(
      manager,
      _FakeNotificationRepository(enabled: true),
    )..load();
    addTearDown(cubit.close);

    await tester.pumpWidget(_harness(cubit));
    await tester.pumpAndSettle();

    expect(find.byKey(NavProfileKey.notificationOption), findsOneWidget);
    expect(find.byKey(NavProfileKey.notificationSwitch), findsOneWidget);
    final astrologySubtitle = find.byKey(NavProfileKey.astrologySystemSubtitle);
    expect(astrologySubtitle, findsOneWidget);
    expect(tester.widget<Text>(astrologySubtitle).data, 'Sidereal Astrology');
    expect(
      tester
          .widget<AppSwitch>(find.byKey(NavProfileKey.notificationSwitch))
          .value,
      isTrue,
    );
    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.notificationStatus)).data,
      'Enabled',
    );
  });

  testWidgets('shows the ornamental settings dialog after permission denial', (
    tester,
  ) async {
    final manager = _FakeNotificationPermissionManager(
      NotificationPermissionState.denied,
    );
    final cubit = NotificationStatusCubit(
      manager,
      _FakeNotificationRepository(enabled: true),
    )..load();
    addTearDown(cubit.close);

    await tester.pumpWidget(_harness(cubit));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavProfileKey.notificationSwitch));
    await tester.pumpAndSettle();

    expect(
      find.byKey(NavProfileKey.notificationSettingsDialog),
      findsOneWidget,
    );
    expect(find.byKey(NavProfileKey.notificationSettingsOpen), findsOneWidget);

    await tester.tap(find.byKey(NavProfileKey.notificationSettingsOpen));
    await tester.pumpAndSettle();

    expect(manager.openSettingsCalls, 1);
    expect(find.byKey(NavProfileKey.notificationSettingsDialog), findsNothing);
  });

  testWidgets(
    'turning notifications off updates app state without opening settings',
    (tester) async {
      final manager = _FakeNotificationPermissionManager(
        NotificationPermissionState.authorized,
      );
      final repository = _FakeNotificationRepository(enabled: true);
      final cubit = NotificationStatusCubit(manager, repository)..load();
      addTearDown(cubit.close);

      await tester.pumpWidget(_harness(cubit));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NavProfileKey.notificationSwitch));
      await tester.pumpAndSettle();

      expect(repository.setCalls, [false]);
      expect(manager.openSettingsCalls, 0);
      expect(
        tester
            .widget<AppSwitch>(find.byKey(NavProfileKey.notificationSwitch))
            .value,
        isFalse,
      );
    },
  );

  testWidgets('shows create PIN until the auth user has a journal PIN', (
    tester,
  ) async {
    final cubit = NotificationStatusCubit(
      _FakeNotificationPermissionManager(
        NotificationPermissionState.authorized,
      ),
      _FakeNotificationRepository(enabled: true),
    )..load();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      _harness(
        cubit,
        user: const UserEntity(
          id: 'user-1',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
          hasJournalPin: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.journalPinDescription)).data,
      'Create PIN',
    );
  });

  testWidgets('shows change PIN after the auth user creates a journal PIN', (
    tester,
  ) async {
    final cubit = NotificationStatusCubit(
      _FakeNotificationPermissionManager(
        NotificationPermissionState.authorized,
      ),
      _FakeNotificationRepository(enabled: true),
    )..load();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      _harness(
        cubit,
        user: const UserEntity(
          id: 'user-1',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
          hasJournalPin: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(NavProfileKey.journalPinDescription)).data,
      'Change PIN',
    );
  });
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
    enabled = value;
    return value;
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

Widget _harness(NotificationStatusCubit cubit, {UserEntity? user}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        navigatorKey: rootNavigatorKey,
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(
              create: (_) =>
                  user == null ? TestAuthBloc() : TestAuthBloc(user: user),
            ),
            BlocProvider<AppLanguageBloc>(
              create: (_) =>
                  testAppLanguageBloc()
                    ..add(const AppLanguageEvent.initialRequested()),
            ),
            BlocProvider<NotificationStatusCubit>.value(value: cubit),
          ],
          child: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  PreferencesSection(
                    onReadingVoicePressed: _noop,
                    onReadingDepthPressed: _noop,
                    onLanguagePressed: _noop,
                  ),
                  ProfileExtraSettings(
                    onJournalPinPressed: _noop,
                    onAstrologySystemPressed: _noop,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

void _noop() {}

final class _FakeNotificationPermissionManager
    implements INotificationPermissionManager {
  _FakeNotificationPermissionManager(this.status);

  NotificationPermissionState status;
  int openSettingsCalls = 0;

  @override
  Future<NotificationPermissionState> getNotificationPermission() async =>
      status;

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async =>
      status;

  @override
  Future<void> openNotificationSettings() async => openSettingsCalls++;
}
