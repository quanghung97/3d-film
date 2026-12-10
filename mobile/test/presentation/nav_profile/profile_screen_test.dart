import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/notification/entities/device_platform.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/entities/notification_permission_state.dart';
import 'package:astara/domain/notification/i_notification_permission_manager.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/user/i_interpretation_preferences_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/profile_screen.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';

import '../../support/test_auth_bloc.dart';
import '../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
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

  testWidgets(
    'delete account dialog keeps the 30-day copy and has a close control',
    (tester) async {
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            navigatorKey: rootNavigatorKey,
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: _ProfileHarness(
                user: UserEntity(
                  id: 'test-user',
                  isNewUser: false,
                  hasCompletedOnboarding: true,
                  language: 'vi',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final deleteAccount = find.byKey(NavProfileKey.deleteAccountTitle);
      await tester.ensureVisible(deleteAccount);
      await tester.tap(deleteAccount);
      await tester.pumpAndSettle();
      expect(
        find.byKey(NavProfileKey.deleteAccountClose).hitTestable(),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(find.byKey(NavProfileKey.deleteAccountDescription))
            .data,
        contains('30 ngày'),
      );
      final descriptionStyle = tester
          .widget<Text>(find.byKey(NavProfileKey.deleteAccountDescription))
          .style!;
      expect(descriptionStyle.height, greaterThanOrEqualTo(1.25));
      await tester.ensureVisible(find.byKey(NavProfileKey.deleteAccountCancel));
      await tester.tap(find.byKey(NavProfileKey.deleteAccountCancel));
      await tester.pumpAndSettle();
      expect(find.byKey(NavProfileKey.deleteAccountDialog), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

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

  testWidgets('language selection leaves auth startup to the app boundary', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          navigatorKey: rootNavigatorKey,
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: _ProfileHarness(
              user: UserEntity(
                id: 'test-user',
                isNewUser: false,
                hasCompletedOnboarding: true,
                language: 'en',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final languageTile = find.byKey(NavProfileKey.languagePreferenceTile);
    final authBloc =
        tester.element(languageTile).read<AuthBloc>() as TestAuthBloc;
    await tester.ensureVisible(languageTile);
    await tester.tap(languageTile);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavProfileKey.languageOption('en')));
    await tester.pumpAndSettle();
    expect(
      authBloc.dispatchedEvents.whereType<AuthStartupRequested>(),
      isEmpty,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'matches the Profile frame and keeps secondary settings reachable',
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 869)
        ..padding = const FakeViewPadding(top: 44);
      addTearDown(tester.view.resetPadding);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            navigatorKey: rootNavigatorKey,
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: RepaintBoundary(
                key: NavProfileKey.evidence,
                child: _ProfileHarness(
                  user: UserEntity(
                    id: 'profile-layout',
                    isNewUser: false,
                    hasCompletedOnboarding: true,
                    language: 'en',
                    name: 'Arjuna',
                    email: 'arjuna@lifelight.ast',
                    readingVoice: ReadingVoiceEnum.poeticStoryteller,
                    readingLength: ReadingDepthEnum.balanced,
                    hasJournalPin: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final email = find.byKey(NavProfileKey.userEmail);
      expect(tester.widget<Text>(email).style?.fontFamily, 'IBM Plex Mono');
      expect(tester.getTopLeft(email).dx, 88);
      final back = find.byKey(NavProfileKey.back);
      expect(tester.getRect(back), const Rect.fromLTWH(20, 64, 32, 32));
      expect(
        tester.getRect(find.byKey(NavProfileKey.avatar)),
        const Rect.fromLTWH(24, 124, 48, 48),
      );
      final voice = find.byKey(NavProfileKey.readingVoiceTitle);
      final colors = tester.element(voice).appColors;
      _expectTextStyle(
        tester,
        voice,
        14,
        FontWeight.w500,
        17.92,
        colors.text.base.white,
      );
      expect(tester.getTopLeft(voice).dy, closeTo(216, 2));
      expect(
        tester.getTopLeft(find.byKey(NavProfileKey.subscriptionTitle)).dy,
        closeTo(524, 3),
      );
      expect(
        tester.getTopLeft(find.byKey(NavProfileKey.termsTitle)).dy,
        closeTo(675, 3),
      );
      final deleteAccount = find.byKey(NavProfileKey.deleteAccountTitle);
      expect(
        tester.widget<Text>(deleteAccount).style?.color,
        colors.status.error,
      );
      expect(deleteAccount.hitTestable(), findsOneWidget);
      expect(find.byKey(NavProfileKey.subscriptionSectionTitle), findsNothing);
      expect(find.byKey(NavProfileKey.legalsSectionTitle), findsNothing);
      final pin = find.byKey(NavProfileKey.journalPinTile);
      expect(pin.hitTestable(), findsNothing);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          NavProfileKey.evidence,
          screen: 'profile',
          state: 'figma-default',
          locale: 'en',
          theme: 'western',
        ),
      );

      await tester.ensureVisible(pin);
      await tester.pumpAndSettle();
      expect(pin.hitTestable(), findsOneWidget);
      expect(find.byKey(NavProfileKey.astrologySystemTile), findsOneWidget);
      tester.view.physicalSize = const Size(320, 680);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}

void _expectTextStyle(
  WidgetTester tester,
  Finder text,
  double fontSize,
  FontWeight fontWeight,
  double lineHeight,
  Color color,
) {
  final style = tester.widget<Text>(text).style!;
  expect(style.fontFamily, AppTokenFontFamilies.serif);
  expect(style.fontSize, fontSize);
  expect(style.fontWeight, fontWeight);
  expect(style.height! * fontSize, closeTo(lineHeight, 0.01));
  expect(style.letterSpacing, 0);
  expect(style.color, color);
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
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  const _UserRepository(this.user);

  final UserEntity user;

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<UserEntity> fetchMe() async => user;

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();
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
  @override
  Future<NotificationEntity> getNotification(String notificationId) =>
      throw UnimplementedError();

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
