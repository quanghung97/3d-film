import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/user/i_interpretation_preferences_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/bottom_sheet/astrology_system_sheet.dart';
import 'package:lifelight/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:lifelight/presentation/paywall/keys/paywall_key.dart';

import '../../../../support/test_auth_bloc.dart';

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

  testWidgets(
    'free user sees the gated Vedic option and tapping it opens the paywall',
    (tester) async {
      final authBloc = TestAuthBloc();
      final preferencesRepository = _FakePreferencesRepository();
      final preferencesBloc =
          InterpretationPreferencesBloc(
            preferencesRepository,
            const NoopAnalyticsService(),
          )..add(
            InterpretationPreferencesEvent.initial(
              astrologyMode: AstrologyMode.western,
            ),
          );
      addTearDown(authBloc.close);
      addTearDown(preferencesBloc.close);

      final router = _router();
      addTearDown(router.dispose);
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();
      final hostContext = tester.element(find.byKey(_hostKey));

      final sheetFuture = AppBottomSheet.show<void>(
        context: hostContext,
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<InterpretationPreferencesBloc>.value(
              value: preferencesBloc,
            ),
          ],
          child: const AstrologySystemBottomSheet(),
        ),
      );
      await tester.pumpAndSettle();

      final westernTitle = find.byKey(NavProfileKey.astrologyWesternTitle);
      expect(westernTitle, findsOneWidget);
      expect(tester.widget<Text>(westernTitle).data, 'Sidereal Astrology');

      expect(find.byKey(NavProfileKey.astrologyVedicOverlay), findsOneWidget);
      expect(find.byKey(NavProfileKey.astrologyVedicLock), findsOneWidget);
      expect(
        tester
            .widget<Opacity>(find.byKey(NavProfileKey.astrologyVedicOverlay))
            .opacity,
        0.5,
      );
      expect(
        tester
            .widget<Opacity>(find.byKey(NavProfileKey.astrologyVedicOverlay))
            .child,
        isA<Row>(),
        reason: 'the gate opacity must not fade the option background',
      );
      expect(
        _surfaceColor(tester, NavProfileKey.astrologyVedicSurface),
        _surfaceColor(tester, NavProfileKey.astrologyWesternSurface),
      );
      expect(
        tester.getTopLeft(find.byKey(NavProfileKey.astrologyVedicSurface)).dy -
            tester
                .getBottomLeft(
                  find.byKey(NavProfileKey.astrologyWesternSurface),
                )
                .dy,
        greaterThan(0),
        reason: 'astrology options should have visible separation',
      );
      expect(
        tester.getRect(find.byKey(NavProfileKey.astrologyVedicTitle)).left,
        greaterThan(
          tester.getRect(find.byKey(NavProfileKey.astrologyVedicOption)).left +
              8,
        ),
      );

      await tester.tap(find.byKey(NavProfileKey.astrologyVedicOption));
      await tester.pumpAndSettle();

      expect(find.byKey(PaywallKey.closeButton), findsOneWidget);
      expect(preferencesRepository.updateAstrologyModeCallCount, 0);

      router.pop();
      await tester.pumpAndSettle();
      Navigator.of(hostContext, rootNavigator: true).pop();
      await sheetFuture;
    },
  );

  testWidgets('Pro user can select Vedic without opening the paywall', (
    tester,
  ) async {
    const user = UserEntity(
      id: 'pro-user',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      plan: PaymentPlan.pro,
    );
    final authBloc = TestAuthBloc(user: user);
    final preferencesRepository = _FakePreferencesRepository(
      updatedUser: user.copyWith(mode: AstrologyMode.vedic),
    );
    final preferencesBloc =
        InterpretationPreferencesBloc(
          preferencesRepository,
          const NoopAnalyticsService(),
        )..add(
          InterpretationPreferencesEvent.initial(
            astrologyMode: AstrologyMode.western,
          ),
        );
    addTearDown(authBloc.close);
    addTearDown(preferencesBloc.close);

    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();
    final hostContext = tester.element(find.byKey(_hostKey));

    final sheetFuture = AppBottomSheet.show<void>(
      context: hostContext,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<InterpretationPreferencesBloc>.value(
            value: preferencesBloc,
          ),
        ],
        child: const AstrologySystemBottomSheet(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(NavProfileKey.astrologyVedicOverlay), findsNothing);
    expect(find.byKey(NavProfileKey.astrologyVedicLock), findsNothing);
    expect(
      _surfaceColor(tester, NavProfileKey.astrologyVedicSurface),
      Colors.transparent,
    );

    await tester.tap(find.byKey(NavProfileKey.astrologyVedicOption));
    await tester.pumpAndSettle();

    expect(preferencesRepository.updateAstrologyModeCallCount, 1);
    expect(preferencesRepository.lastAstrologyMode, AstrologyMode.vedic);
    expect(find.byKey(PaywallKey.closeButton), findsNothing);
    expect(find.byKey(NavProfileKey.astrologySystemSheet), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await sheetFuture;
  });
}

const _hostKey = ValueKey<String>('test.astrologySystemHost');

GoRouter _router() => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: Routes.home,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const Scaffold(
        body: ColoredBox(
          key: _hostKey,
          color: Colors.black,
          child: SizedBox.expand(),
        ),
      ),
    ),
    GoRoute(
      path: Routes.paywall,
      builder: (context, state) => Scaffold(
        body: IconButton(
          key: PaywallKey.closeButton,
          onPressed: context.pop,
          icon: const Icon(Icons.close),
        ),
      ),
    ),
  ],
);

Widget _app(GoRouter router) => MaterialApp.router(
  routerConfig: router,
  theme: AppTheme.western,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
);

Color? _surfaceColor(WidgetTester tester, Key key) {
  final surface = tester.widget<Container>(find.byKey(key));
  return (surface.decoration! as BoxDecoration).color;
}

final class _FakePreferencesRepository
    implements IInterpretationPreferencesRepository {
  _FakePreferencesRepository({this.updatedUser});

  final UserEntity? updatedUser;
  int updateAstrologyModeCallCount = 0;
  AstrologyMode? lastAstrologyMode;

  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) async {
    updateAstrologyModeCallCount++;
    lastAstrologyMode = mode;
    return updatedUser ?? UserEntity.empty();
  }

  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice) =>
      throw UnimplementedError();

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth) =>
      throw UnimplementedError();
}
