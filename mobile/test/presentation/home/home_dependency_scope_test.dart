import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/user/i_interpretation_preferences_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/widgets/chart_rectification_card.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/setting_reading_depth_screen.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/setting_reading_voice_screen.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';

import '../../support/fake_rectification_repository.dart';
import '../../support/test_auth_bloc.dart';

/// Leaf widgets take their controllers from the composition boundary above
/// them, so each mounts in isolation against explicit fakes.
///
/// The container is deliberately left empty for the whole file: if any widget
/// under test still reached for `sl`, these would throw rather than pass.
void main() {
  setUp(() async {
    await sl.reset();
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
    'the rectification CTA resolves its destination through the cubit it was '
    'given, with an empty container',
    (tester) async {
      expect(
        sl.isRegistered<RectificationEntryCubit>(),
        isFalse,
        reason: 'the point of the test is that nothing is registered',
      );

      final repository = FakeRectificationRepository();
      final router = _rectificationRouter(
        createEntry: () => RectificationEntryCubit(repository),
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(_routedHarness(router));
      await tester.pumpAndSettle();

      final cta = find.byKey(ChartKey.rectificationCard);
      expect(cta, findsOneWidget);
      await tester.tap(cta);
      await tester.pumpAndSettle();

      expect(repository.recommendationCallCount, 1);
      expect(find.byKey(_introKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the reading-voice screen seeds from the user through the bloc the route '
    'composed, with an empty container',
    (tester) async {
      expect(sl.isRegistered<InterpretationPreferencesBloc>(), isFalse);

      final repository = _FakePreferencesRepository();
      final authBloc = TestAuthBloc(user: _voiceUser);
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        _screenHarness(
          authBloc: authBloc,
          child: SettingReadingVoiceScreen(
            createPreferences: () => InterpretationPreferencesBloc(
              repository,
              const NoopAnalyticsService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(
        find.byKey(NavProfileKey.readingVoiceScrollView),
      );
      expect(
        context.read<InterpretationPreferencesBloc>().state.readingVoice,
        ReadingVoiceEnum.poeticStoryteller,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the reading-depth screen seeds from the user through the bloc the route '
    'composed, with an empty container',
    (tester) async {
      expect(sl.isRegistered<InterpretationPreferencesBloc>(), isFalse);

      final repository = _FakePreferencesRepository();
      final authBloc = TestAuthBloc(user: _depthUser);
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        _screenHarness(
          authBloc: authBloc,
          child: SettingReadingDepthScreen(
            createPreferences: () => InterpretationPreferencesBloc(
              repository,
              const NoopAnalyticsService(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(
        find.byKey(SettingReadingDepthKey.readingDepthScrollView),
      );
      expect(
        context.read<InterpretationPreferencesBloc>().state.readingDepth,
        ReadingDepthEnum.balanced,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a settings route closes the bloc it created when it is left', (
    tester,
  ) async {
    final repository = _FakePreferencesRepository();
    late InterpretationPreferencesBloc created;
    final authBloc = TestAuthBloc(user: _voiceUser);
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      _screenHarness(
        authBloc: authBloc,
        child: SettingReadingVoiceScreen(
          createPreferences: () => created = InterpretationPreferencesBloc(
            repository,
            const NoopAnalyticsService(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(created.isClosed, isFalse);

    // Replacing the subtree unmounts the provider that owns it.
    await tester.pumpWidget(
      _screenHarness(authBloc: authBloc, child: const SizedBox.shrink()),
    );
    await tester.pumpAndSettle();

    expect(
      created.isClosed,
      isTrue,
      reason:
          'BlocProvider(create:) owns the instance and must close it on '
          'dispose — a forwarded .value would leak it',
    );
  });
}

const _introKey = ValueKey<String>('test.rectificationIntro');

const _voiceUser = UserEntity(
  id: 'voice-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  readingVoice: ReadingVoiceEnum.poeticStoryteller,
);

const _depthUser = UserEntity(
  id: 'depth-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  readingLength: ReadingDepthEnum.balanced,
);

GoRouter _rectificationRouter({
  required RectificationEntryCubit Function() createEntry,
}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, state) => Scaffold(
        body: Center(child: ChartRectificationCard(createEntry: createEntry)),
      ),
    ),
    GoRoute(
      path: Routes.rectification,
      builder: (context, state) => const Scaffold(key: _introKey),
    ),
  ],
);

Widget _routedHarness(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
    builder: (context, child) => BlocProvider<AuthBloc>(
      create: (_) => TestAuthBloc(),
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);

Widget _screenHarness({required AuthBloc authBloc, required Widget child}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        navigatorKey: rootNavigatorKey,
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<AuthBloc>.value(value: authBloc, child: child),
      ),
    );

final class _FakePreferencesRepository
    implements IInterpretationPreferencesRepository {
  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) =>
      throw UnimplementedError();

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth) =>
      throw UnimplementedError();

  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice) =>
      throw UnimplementedError();
}
