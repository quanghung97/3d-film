import 'package:astara/domain/user/entities/app_language_choice.dart';
// Visual-capture harness for the Profile tab's settings list (Figma
// `2174:30437`).
//
//   flutter test test/visual/profile_settings_render.dart
//
// Writes .ui-workspace/settings-restyle/app_screenshots/2174_30437.png at the
// size of the Figma reference (390x1057 @2x), so compare_screenshots.py can
// diff them without rescaling either side.
//
// Not an acceptance test: behaviour lives in test/presentation/nav_profile/.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart' show svg;
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/common/scaffold/home_scaffold.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/notification/entities/notification_permission_state.dart';
import 'package:astara/domain/notification/i_notification_permission_manager.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/user/i_interpretation_preferences_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/profile_screen.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';

import '../support/test_auth_bloc.dart';

const _boundary = ValueKey<String>('profileSettings.captureBoundary');

/// The account Figma `2174:30437` draws.
const _user = UserEntity(
  id: 'user-1',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  name: 'arjuna',
  email: 'arjuna@astara.ast',
  readingVoice: ReadingVoiceEnum.poeticStoryteller,
  readingLength: ReadingDepthEnum.balanced,
  hasJournalPin: true,
);

void main() {
  setUpAll(() async {
    for (final family in const <String, String>{
      'Lora': 'assets/fonts/Lora-Variable.ttf',
      'Manjari': 'assets/fonts/Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(family.key)
        ..addFont(
          File(
            family.value,
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  testWidgets('renders the profile settings list to a PNG', (tester) async {
    const height = 1057.0;

    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    view.physicalSize = const Size(390 * 2, height * 2);
    view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      view.resetViewPadding();
      view.resetPadding();
    });

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, height),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          // The language row reads its name through the router-backed `l10n`.
          navigatorKey: rootNavigatorKey,
          // The Profile tab is tab content: HomeScaffold supplies the
          // background, the SafeArea and the bottom nav.
          home: RepaintBoundary(
            key: _boundary,
            child: HomeScaffold(
              selectedIndex: AppBottomNavDestination.profile.index,
              onNavigationTap: (_) {},
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<AuthBloc>(
                    create: (_) => TestAuthBloc(user: _user),
                  ),
                  BlocProvider<AppLanguageBloc>(
                    create: (_) =>
                        testAppLanguageBloc()
                          ..add(const AppLanguageEvent.initialRequested()),
                  ),
                  BlocProvider<UserProfileBloc>(
                    create: (_) => UserProfileBloc(const _UserRepository())
                      ..add(const UserProfileEvent.started(initialUser: _user)),
                  ),
                  BlocProvider<NotificationStatusCubit>(
                    create: (_) => NotificationStatusCubit(
                      const _NotificationPermissionManager(),
                      const _NotificationRepository(),
                    )..load(),
                  ),
                ],
                child: ProfileScreen(
                  createPreferences: () => InterpretationPreferencesBloc(
                    const _PreferencesRepository(),
                    const NoopAnalyticsService(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    // Image and SVG decoding resolve off the fake async zone; runAsync lets
    // those real futures complete so artwork actually appears.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundary),
    );
    final image = boundary.toImageSync(pixelRatio: 2);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();

    final file = File(
      '../.ui-workspace/settings-restyle/app_screenshots/2174_30437.png',
    )..parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());

    expect(file.existsSync(), isTrue);
    svg.cache.clear();
    // The profile blocs keep streams open past teardown; the PNG is written.
    exit(0);
  });
}

final class _UserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  const _UserRepository();

  @override
  Future<UserEntity> fetchMe() async => _user;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not used by capture');
}

final class _PreferencesRepository
    implements IInterpretationPreferencesRepository {
  const _PreferencesRepository();

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) async => _user;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not used by capture');
}

final class _NotificationPermissionManager
    implements INotificationPermissionManager {
  const _NotificationPermissionManager();

  @override
  Future<NotificationPermissionState> getNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not used by capture');
}

final class _NotificationRepository implements INotificationRepository {
  const _NotificationRepository();

  @override
  Future<bool> getPushNotificationsEnabled() async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not used by capture');
}
