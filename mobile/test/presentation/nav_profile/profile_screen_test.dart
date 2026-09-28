import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/profile_screen.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:lifelight/presentation/notification/cubit/notification_status_cubit.dart';

import '../../support/test_auth_bloc.dart';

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

  testWidgets('Create PIN opens setup instead of the change-PIN route', (
    tester,
  ) async {
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: _ProfileHarness(
              user: UserEntity(
                id: 'user-1',
                isNewUser: false,
                hasCompletedOnboarding: true,
                language: 'en',
                hasJournalPin: false,
              ),
            ),
          ),
        ),
        GoRoute(
          path: Routes.journalPin,
          builder: (_, _) => const Scaffold(key: _pinSetupRouteKey),
        ),
        GoRoute(
          path: Routes.journalChangePin,
          builder: (_, _) => const Scaffold(key: _changePinRouteKey),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp.router(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final createPin = find.byKey(NavProfileKey.journalPinTile);
    await tester.ensureVisible(createPin);
    await tester.tap(createPin);
    await tester.pumpAndSettle();

    expect(find.byKey(_pinSetupRouteKey), findsOneWidget);
    expect(find.byKey(_changePinRouteKey), findsNothing);
  });
}

const _pinSetupRouteKey = ValueKey<String>('test.pinSetupRoute');
const _changePinRouteKey = ValueKey<String>('test.changePinRoute');

class _ProfileHarness extends StatelessWidget {
  const _ProfileHarness({required this.user});

  final UserEntity user;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>(create: (_) => TestAuthBloc(user: user)),
      BlocProvider<AppLanguageBloc>(
        create: (_) =>
            testAppLanguageBloc()
              ..add(const AppLanguageEvent.initialRequested()),
      ),
      BlocProvider<UserProfileBloc>(
        create: (_) =>
            UserProfileBloc(_UserRepository(user))
              ..add(UserProfileEvent.started(initialUser: user)),
      ),
      BlocProvider<NotificationStatusCubit>(
        create: (_) => NotificationStatusCubit(
          const _GrantedNotificationPermissionManager(),
          const _NotificationRepository(),
        )..load(),
      ),
    ],
    child: ProfileScreen(
      createPreferences: () => InterpretationPreferencesBloc(
        _PreferencesRepository(user),
        const NoopAnalyticsService(),
      ),
    ),
  );
}

class _UserRepository implements IUserRepository {
  const _UserRepository(this.user);

  final UserEntity user;

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<UserEntity> fetchMe() async => user;
}

class _PreferencesRepository implements IInterpretationPreferencesRepository {
  const _PreferencesRepository(this.user);

  final UserEntity user;

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) async => user;

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth) async =>
      user;

  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice) async =>
      user;
}

class _GrantedNotificationPermissionManager
    implements INotificationPermissionManager {
  const _GrantedNotificationPermissionManager();

  @override
  Future<NotificationPermissionState> getNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async =>
      NotificationPermissionState.authorized;
}

class _NotificationRepository implements INotificationRepository {
  const _NotificationRepository();

  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = 20,
  }) async =>
      const NotificationPageEntity(notifications: [], hasNextPage: false);

  @override
  Future<bool> getPushNotificationsEnabled() async => true;

  @override
  Future<void> markRead(String notificationId) async {}

  @override
  Future<void> registerDeviceToken({
    required String token,
    required DevicePlatform platform,
  }) async {}

  @override
  Future<bool> setPushNotificationsEnabled(bool enabled) async => enabled;

  @override
  Future<void> unregisterDeviceToken(String token) async {}
}
