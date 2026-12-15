import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'dart:async';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/app/app.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/keys/app_toast_key.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/common/widgets/loading/app_loading_dialog.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/login/keys/login_keys.dart';
import 'package:astara/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import '../../support/film_test_doubles.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/app/router/analytics_route_screens.dart';
import '../../core/analytics/fake_analytics_service.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/notification/entities/notification_permission_state.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/domain/location/i_location_manager.dart';
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/presentation/film/film_screen.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/domain/notification/i_notification_permission_manager.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/core/identifiers/client_message_id_generator.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/life_map_house_detail.dart';
import 'package:astara/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import '../../support/fake_life_map_basic_info_repository.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_detail.dart';
import 'package:astara/domain/conversation/entities/conversation_language.dart';
import 'package:astara/domain/conversation/entities/conversation_message.dart';
import 'package:astara/domain/conversation/entities/conversation_message_page.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_persona.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_stream_event.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_turn_page.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/i_first_glimpse_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/user/i_interpretation_preferences_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/aha_moment/aha_moment_screen.dart';
import 'package:astara/presentation/aha_moment/keys/aha_moment_key.dart';
import 'package:astara/presentation/current_subscription/keys/current_subscription_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/domain/conversation/entities/conversation_transit.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/shared/utils/app_utils.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/synastry/bloc/synastry_letters_bloc.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:astara/presentation/paywall/keys/paywall_key.dart';
import 'package:astara/core/theme/app_theme.dart';

import '../../support/conversation_location_test_doubles.dart';
import '../../support/test_auth_bloc.dart' show testAppLanguageBloc;
import '../../support/fake_rectification_repository.dart';
import '../../support/home_dependencies_fixture.dart';
import '../../support/fake_transit_repository.dart';
import '../../support/fake_upcoming_transit_cache.dart';
import '../../support/conversation_repository_test_stubs.dart';
import '../../support/notification_repository_test_stubs.dart';

final class _DeferredFirstGlimpseRepository implements IFirstGlimpseRepository {
  final requests = <Completer<List<OnboardingSignature>>>[];
  @override
  Future<List<OnboardingSignature>> getSignatures() {
    final request = Completer<List<OnboardingSignature>>();
    requests.add(request);
    return request.future;
  }
}

final class _SavedFirstGlimpseRepository implements IFirstGlimpseRepository {
  int reads = 0;
  @override
  Future<List<OnboardingSignature>> getSignatures() async {
    reads++;
    return const [
      OnboardingSignature(
        id: 'saved',
        insight: 'Saved reading',
        question: 'Saved question?',
      ),
    ];
  }
}

void main() {
  registerLogoutJourney();
  registerProfileAccountSettingsJourney();
  testWidgets('Birth Chart uses the Core Vedic Film source', (tester) async {
    mockFilmPreferences();
    await sl.reset();
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    addTearDown(sl.reset);
    final auth = _TestAuthBloc()
      ..setState(const AuthState.authenticated(_user));
    final router = buildAppRouter(auth);
    addTearDown(auth.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, auth));
    await tester.pumpAndSettle();
    router.go(Routes.birthChart);
    await tester.pumpAndSettle();
    final film = tester
        .element(find.byKey(FilmKey.backScope))
        .findAncestorWidgetOfExactType<FilmScreen>()!;
    expect(film.repository, same(sl<IFilmRepository>()));
    expect(film.localOverview, isFalse);
    expect(film.downloadMissingVoicePack, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('analytics maps all production routes to stable screen names', (
    tester,
  ) async {
    final auth = _TestAuthBloc();
    final router = buildAppRouter(auth);
    addTearDown(auth.close);
    addTearDown(router.dispose);
    Iterable<GoRoute> routes(List<RouteBase> entries) sync* {
      for (final entry in entries) {
        if (entry is GoRoute) yield entry;
        yield* routes(entry.routes);
      }
    }

    for (final route in routes(router.configuration.routes)) {
      if (route.path == Routes.componentAudit) continue;
      expect(route.name, isNotNull, reason: route.path);
      expect(
        analyticsRouteScreens.containsKey(route.name),
        isTrue,
        reason: route.path,
      );
    }
    expect(
      AnalyticsScreen.values.map((screen) => screen.screenName).toSet(),
      hasLength(AnalyticsScreen.values.length),
    );
  });

  testWidgets('analytics follows actual router tabs, root screen and back', (
    tester,
  ) async {
    _registerNotificationBadgeCubit();
    addTearDown(sl.reset);
    final analytics = FakeAnalyticsService();
    final auth = _TestAuthBloc();
    final router = buildAppRouter(auth, analytics: analytics);
    addTearDown(auth.close);
    addTearDown(router.dispose);
    auth.setState(const AuthState.authenticated(_user));
    await tester.pumpWidget(
      BlocProvider<AppLanguageBloc>(
        create: (_) => testAppLanguageBloc(),
        child: _routerHarness(router, auth),
      ),
    );
    await tester.pumpAndSettle();
    expect(analytics.screens, isNotEmpty);
    expect(analytics.screens.last, AnalyticsScreen.home);
    await _selectSidebar(tester, AppBottomNavDestination.profile);
    expect(analytics.screens.last, AnalyticsScreen.profile);
    router.push<void>(
      Routes.ahaMoment,
      extra: const AhaMomentRouteArgs(openPaywallOnContinue: false),
    );
    await tester.pumpAndSettle();
    expect(analytics.screens.last, AnalyticsScreen.ahaMoment);
    router.pop();
    await tester.pumpAndSettle();
    expect(analytics.screens.last, AnalyticsScreen.profile);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Life Map is registered and reachable only when authenticated', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    authBloc.setState(const AuthState.authenticated(_user));
    expect(await _redirectFor(router, context, Routes.lifeMap), isNull);
    final route = router.configuration.routes
        .expand((route) => route is ShellRoute ? route.routes : [route])
        .expand((route) => route is ShellRoute ? route.routes : [route])
        .whereType<GoRoute>()
        .where((route) => route.path == Routes.lifeMap);
    expect(route, hasLength(1));
    authBloc.setState(const AuthState.unauthenticated());
    expect(await _redirectFor(router, context, Routes.lifeMap), Routes.login);
  });

  testWidgets('house detail route validates snapshot and requires auth', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    authBloc.setState(const AuthState.authenticated(_user));
    expect(
      await _redirectFor(router, context, Routes.lifeMapHouseDetail),
      isNull,
    );
    final route = router.configuration.routes
        .expand((route) => route is ShellRoute ? route.routes : [route])
        .expand((route) => route is ShellRoute ? route.routes : [route])
        .whereType<GoRoute>()
        .singleWhere((route) => route.path == Routes.lifeMapHouseDetail);
    expect(route.builder, isNotNull);
    authBloc.setState(const AuthState.unauthenticated());
    expect(
      await _redirectFor(router, context, Routes.lifeMapHouseDetail),
      Routes.login,
    );
  });

  testWidgets('planet detail route is nested with basic info and needs auth', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    authBloc.setState(const AuthState.authenticated(_user));
    expect(
      await _redirectFor(router, context, Routes.lifeMapPlanetDetail),
      isNull,
    );
    final basicInfoShell = router.configuration.routes
        .whereType<ShellRoute>()
        .expand((route) => route.routes)
        .whereType<ShellRoute>()
        .singleWhere(
          (shell) => shell.routes.whereType<GoRoute>().any(
            (route) => route.path == Routes.lifeMapHouseDetail,
          ),
        );
    final route = basicInfoShell.routes.whereType<GoRoute>().singleWhere(
      (route) => route.path == Routes.lifeMapPlanetDetail,
    );
    expect(route.builder, isNotNull);
    authBloc.setState(const AuthState.unauthenticated());
    expect(
      await _redirectFor(router, context, Routes.lifeMapPlanetDetail),
      Routes.login,
    );
  });

  lifeMapPriestQuestionRoutingTests();

  testWidgets('Synastry letters route is reachable only when authenticated', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    authBloc.setState(const AuthState.authenticated(_user));
    expect(await _redirectFor(router, context, Routes.synastryLetters), isNull);

    authBloc.setState(const AuthState.unauthenticated());
    expect(
      await _redirectFor(router, context, Routes.synastryLetters),
      Routes.login,
    );
  });

  testWidgets('the sealed envelope route stays reachable when authenticated', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    authBloc.setState(const AuthState.authenticated(_user));
    expect(
      await _redirectFor(router, context, Routes.synastryResultPath('t1')),
      isNull,
      reason: 'opening a letter must not bounce the reader back home',
    );
  });

  testWidgets('a Synastry reading launch stays reachable only with auth', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    final locations = [
      Routes.synastryReadingLaunchPath('turn-7'),
      Routes.synastryReadingLaunchPath('turn/with spaces'),
    ];

    authBloc.setState(const AuthState.authenticated(_user));
    for (final location in locations) {
      expect(
        await _redirectFor(router, context, location),
        isNull,
        reason: 'an opened letter must not redirect to another Home shell',
      );
    }
    for (final location in [
      '/synastry/reading/open',
      '/synastry/reading/open/',
      '/synastry/reading/open/turn-7/extra',
    ]) {
      expect(await _redirectFor(router, context, location), Routes.home);
    }

    authBloc.setState(const AuthState.unauthenticated());
    for (final location in locations) {
      expect(await _redirectFor(router, context, location), Routes.login);
    }
  });

  testWidgets('a Synastry turn link reaches its registered letters route', (
    tester,
  ) async {
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    addTearDown(sl.reset);
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();
    router.go(Routes.synastryLettersPath('turn-7'));
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      Routes.synastryLetters,
    );
    expect(
      router.routeInformationProvider.value.uri.queryParameters['turnId'],
      'turn-7',
    );
  });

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

  testWidgets('a Pro onboarding Aha moment pops Home only on Continue', (
    tester,
  ) async {
    _registerNotificationBadgeCubit();
    addTearDown(() => sl.unregister<NotificationBadgeCubit>());

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.screen), findsOneWidget);

    router.push(
      Routes.ahaMoment,
      extra: const AhaMomentRouteArgs(openPaywallOnContinue: false),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);

    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AhaMomentKey.screen), findsNothing);
    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, Routes.home);
  });

  testWidgets(
    'a free onboarding Aha moment opens Paywall only on Continue and Continue Free reaches Home',
    (tester) async {
      await sl.reset();
      sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
      _registerNotificationBadgeCubit();
      addTearDown(sl.reset);

      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(router, authBloc));
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pumpAndSettle();

      router.push(
        Routes.ahaMoment,
        extra: const AhaMomentRouteArgs(openPaywallOnContinue: true),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      router.routeInformationProvider.routerReportsNewRouteInformation(
        router.routeInformationParser.restoreRouteInformation(
          router.routerDelegate.currentConfiguration,
        )!,
      );
      authBloc.setState(
        AuthState.authenticated(_user.copyWith(language: 'vi')),
      );
      await tester.pumpAndSettle();
      final aha =
          router.routerDelegate.currentConfiguration.last
              as ImperativeRouteMatch;
      expect(aha.matches.extra, isA<AhaMomentRouteArgs>());
      expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);

      await tester.tap(find.byKey(AhaMomentKey.continueButton));
      await tester.pumpAndSettle();
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsOneWidget);

      await tester.tap(find.byKey(PaywallKey.continueWithFreeButton));
      await tester.pumpAndSettle();

      expect(find.byKey(PaywallKey.continueWithFreeButton), findsNothing);
      expect(find.byKey(AhaMomentKey.screen), findsNothing);
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, Routes.home);
    },
  );

  testWidgets(
    'first same-phase auth emission preserves an initialized Aha route',
    (tester) async {
      await sl.reset();
      sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
      _registerNotificationBadgeCubit();
      addTearDown(sl.reset);
      final authBloc = _QuietAuthBloc();
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pump();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerHarness(router, authBloc));
      await tester.pumpAndSettle();
      router.push(
        Routes.ahaMoment,
        extra: const AhaMomentRouteArgs(openPaywallOnContinue: true),
      );
      await tester.pumpAndSettle();
      router.routeInformationProvider.routerReportsNewRouteInformation(
        router.routeInformationParser.restoreRouteInformation(
          router.routerDelegate.currentConfiguration,
        )!,
      );
      authBloc.setState(
        AuthState.authenticated(_user.copyWith(language: 'vi')),
      );
      await tester.pumpAndSettle();
      final aha =
          router.routerDelegate.currentConfiguration.last
              as ImperativeRouteMatch;
      expect(aha.matches.extra, isA<AhaMomentRouteArgs>());
      await tester.tap(find.byKey(AhaMomentKey.continueButton));
      await tester.pumpAndSettle();
      expect(find.byKey(PaywallKey.continueWithFreeButton), findsOneWidget);
    },
  );

  testWidgets('a root Aha route returns Home after Continue Free', (
    tester,
  ) async {
    await sl.reset();
    sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
    _registerNotificationBadgeCubit();
    addTearDown(sl.reset);
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();
    router.go(
      Routes.ahaMoment,
      extra: const AhaMomentRouteArgs(openPaywallOnContinue: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(PaywallKey.continueWithFreeButton));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Aha route swipes every signature card and Continue exits from '
      'a later card', (tester) async {
    _registerNotificationBadgeCubit();
    addTearDown(sl.reset);

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    router.push(
      Routes.ahaMoment,
      extra: const AhaMomentRouteArgs(
        openPaywallOnContinue: false,
        signatures: [
          OnboardingSignature(
            id: 'sig-1',
            insight: '# First\n\nInsight one',
            question: 'Question one?',
          ),
          OnboardingSignature(
            id: 'sig-2',
            insight: '# Second\n\nInsight two',
            question: 'Question two?',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AhaMomentKey.emptyState), findsNothing);
    expect(find.byKey(AhaMomentKey.signatureCard('sig-1')), findsOneWidget);
    expect(find.byKey(AhaMomentKey.signatureContent('sig-1')), findsOneWidget);

    await tester.drag(find.byKey(AhaMomentKey.carousel), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.signatureContent('sig-2')), findsOneWidget);

    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.screen), findsNothing);
    expect(find.byKey(HomeKey.screen), findsOneWidget);
  });

  testWidgets('switching account during First Glimpse load discards old data', (
    tester,
  ) async {
    _registerNotificationBadgeCubit();
    addTearDown(sl.reset);
    final repository = _DeferredFirstGlimpseRepository();
    sl.registerSingleton<IFirstGlimpseRepository>(repository);
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();
    router.go(Routes.ahaMoment);
    await tester.pump();
    await tester.pump();
    expect(repository.requests, hasLength(1));
    authBloc.setState(
      AuthState.authenticated(_user.copyWith(id: 'second-account')),
    );
    await tester.pump();
    await tester.pump();
    expect(repository.requests, hasLength(2));
    repository.requests.first.complete(const [
      OnboardingSignature(
        id: 'old',
        insight: 'Private old data',
        question: '?',
      ),
    ]);
    await tester.pump();
    expect(find.byKey(AhaMomentKey.signatureCard('old')), findsNothing);
    repository.requests.last.complete(const [
      OnboardingSignature(
        id: 'new',
        insight: 'New account reading',
        question: '?',
      ),
    ]);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(AhaMomentKey.signatureContent('new')))
          .data,
      'New account reading',
    );
  });

  testWidgets('a notification Aha route hydrates saved signatures and '
      'Continue goes Home without a paywall', (tester) async {
    _registerNotificationBadgeCubit();
    addTearDown(sl.reset);

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    final savedReading = _SavedFirstGlimpseRepository();
    sl.registerSingleton<IFirstGlimpseRepository>(savedReading);
    router.go(Routes.ahaMoment);
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.emptyState), findsNothing);
    expect(find.byKey(AhaMomentKey.carousel), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(AhaMomentKey.signatureContent('saved')))
          .data,
      'Saved reading',
    );
    expect(savedReading.reads, 1);

    await tester.tap(find.byKey(AhaMomentKey.continueButton));
    await tester.pumpAndSettle();
    expect(find.byKey(AhaMomentKey.screen), findsNothing);
    expect(find.byKey(HomeKey.screen), findsOneWidget);
  });

  testWidgets(
    'a Pro user navigating to the paywall gets Current Subscription',
    (tester) async {
      await sl.reset();
      sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
      _registerNotificationBadgeCubit();
      addTearDown(sl.reset);

      final authBloc = _QuietAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(router, authBloc));
      authBloc.setState(const AuthState.authenticated(_proUser));
      await tester.pumpAndSettle();

      router.push(Routes.paywall);
      await tester.pumpAndSettle();

      expect(find.byKey(CurrentSubscriptionKey.screen), findsOneWidget);
      expect(find.byKey(PaywallKey.startTrialButton), findsNothing);
    },
  );

  testWidgets('a free user navigating to the paywall still gets the paywall', (
    tester,
  ) async {
    await sl.reset();
    sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
    _registerNotificationBadgeCubit();
    addTearDown(sl.reset);

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    router.push(Routes.paywall);
    await tester.pumpAndSettle();

    expect(find.byKey(PaywallKey.startTrialButton), findsOneWidget);
    expect(find.byKey(CurrentSubscriptionKey.screen), findsNothing);
  });

  testWidgets(
    'allows onboarding-required users to reach onboarding, paywall, restore and audit',
    (tester) async {
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      final context = await _buildContext(tester);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      authBloc.setState(const AuthState.onboardingRequired(_onboardingUser));

      expect(await _redirectFor(router, context, Routes.paywall), isNull);
      expect(await _redirectFor(router, context, Routes.onboarding), isNull);
      expect(
        await _redirectFor(router, context, Routes.restorePurchaseConfirm),
        isNull,
      );
      expect(
        await _redirectFor(router, context, Routes.home),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.login),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.splash),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.componentAudit),
        isNull,
      );
      expect(
        await _redirectFor(router, context, Routes.rectification),
        Routes.onboarding,
      );
      expect(
        await _redirectFor(router, context, Routes.ahaMoment),
        Routes.onboarding,
      );
      expect(await _redirectFor(router, context, '/other'), Routes.onboarding);
    },
  );

  testWidgets('preserves redirects for all other auth states', (tester) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    for (final testCase in _redirectCases) {
      authBloc.setState(testCase.authState);

      expect(
        await _redirectFor(router, context, testCase.location),
        testCase.expectedRedirect,
        reason: '${testCase.authState} at ${testCase.location}',
      );
    }

    authBloc.setState(const AuthState.authenticated(_user));
    expect(
      await _redirectFor(router, context, _legacyAskReadReplyLocation),
      Routes.home,
    );
  });

  testWidgets('uses canonical conversation route contracts', (tester) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    authBloc.setState(const AuthState.authenticated(_user));

    expect(await _redirectFor(router, context, _conversationListPath), isNull);
    expect(await _redirectFor(router, context, _conversationDraftPath), isNull);
    expect(
      await _redirectFor(router, context, '/conversations/conversation-1'),
      isNull,
    );
    expect(
      await _redirectFor(
        router,
        context,
        '/conversations/conversation-1/extra',
      ),
      Routes.home,
    );
    expect(
      await _redirectFor(router, context, _legacyAskLetterListPath),
      Routes.home,
    );
    expect(
      await _redirectFor(router, context, _legacyAskPriestPath),
      Routes.home,
    );
  });

  for (final location in [
    Routes.conversationHistory,
    Routes.conversationQuestions,
  ]) {
    testWidgets('$location is registered and requires authentication', (
      tester,
    ) async {
      final auth = _TestAuthBloc();
      final router = buildAppRouter(auth);
      final context = await _buildContext(tester);
      addTearDown(auth.close);
      addTearDown(router.dispose);
      auth.setState(const AuthState.authenticated(_user));
      expect(await _redirectFor(router, context, location), isNull);
      expect(
        _shellContaining(
          router,
          location,
        ).routes.whereType<GoRoute>().where((route) => route.path == location),
        hasLength(1),
      );
      auth.setState(const AuthState.unauthenticated());
      expect(await _redirectFor(router, context, location), Routes.login);
    });
  }

  testWidgets('Ask clock opens standalone History and Back retains Ask', (
    tester,
  ) async {
    await sl.reset();
    _registerNotificationBadgeCubit();
    final repository = _EmptyConversationRepository();
    _registerConversationListBloc(repository: repository);
    addTearDown(sl.reset);
    final auth = _TestAuthBloc();
    final router = buildAppRouter(auth);
    addTearDown(auth.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, auth));
    auth.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();
    router.go(Routes.conversationList);
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    final pending = Completer<ConversationPage>();
    repository.pendingHistory = pending;
    await tester.tap(find.byKey(ConversationComposeKey.askHistory));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(router.state.uri.path, Routes.conversationHistory);
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    expect(pending.isCompleted, isFalse);
    pending.complete(
      const ConversationPage(
        conversations: [],
        endCursor: null,
        hasNextPage: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    expect(find.byKey(HomeKey.openSidebar), findsNothing);
    expect(find.byKey(ConversationListKey.composeButton), findsNothing);
    expect(find.byKey(ConversationListKey.emptyIllustration), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.topics), findsNothing);
    expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
    await tester.tap(find.byKey(ConversationListKey.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.askHistory), findsOneWidget);
    expect(router.canPop(), isFalse);
    for (var cycle = 0; cycle < 2; cycle++) {
      await tester.tap(find.byKey(ConversationComposeKey.askHistory));
      await tester.pumpAndSettle();
      expect(find.byKey(ConversationListKey.screen), findsOneWidget);
      await tester.tap(find.byKey(ConversationListKey.backButton));
      await tester.pumpAndSettle();
      expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('exhausted Ask opens paywall immediately instead of sending', (
    tester,
  ) async {
    await sl.reset();
    sl.registerFactory<PaywallBloc>(_TestPaywallBloc.new);
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    addTearDown(sl.reset);
    final auth = _TestAuthBloc();
    final router = buildAppRouter(auth);
    addTearDown(auth.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, auth));
    auth.setState(
      AuthState.authenticated(
        _user,
        paymentState: _readyConversationEntitlement.copyWith(
          conversationQuota: const ConversationQuotaEntity(
            remaining: 0,
            limit: 3,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.go(Routes.conversationList);
    await tester.pumpAndSettle();
    final field = find.byKey(ConversationComposeKey.askQuestionField);
    await tester.enterText(field, 'Keep this question');
    await tester.pump();
    await tester.ensureVisible(find.byKey(ConversationComposeKey.askSend));
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.paywall);
    expect(find.byKey(PaywallKey.startTrialButton), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.askQuotaToast), findsNothing);
    expect(find.byKey(ConversationDetailKey.screen), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('typed Ask submits once through the production detail route', (
    tester,
  ) async {
    await sl.reset();
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    (sl<ILocationManager>() as FakeLocationManager).checkedPermission =
        LocationPermissionState.whileInUse;
    final repository = _EmptyConversationRepository(acceptCreates: true);
    _registerConversationDetailBloc(
      repository: repository,
      location: FakeLocationManager(testCoordinate())
        ..checkedPermission = LocationPermissionState.whileInUse,
    );
    addTearDown(sl.reset);
    final auth = _TestAuthBloc(
      paymentRepository: _AvailableAskPaymentRepository(),
    );
    final router = buildAppRouter(auth);
    addTearDown(auth.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, auth));
    auth.setState(
      const AuthState.authenticated(
        _user,
        paymentState: _readyConversationEntitlement,
      ),
    );
    await tester.pumpAndSettle();
    router.go(Routes.conversationList);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ConversationComposeKey.askQuestionField),
      'What should I focus on today?',
    );
    await tester.pump();
    expect(
      find.byKey(ConversationComposeKey.askSend).hitTestable(),
      findsOneWidget,
    );
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.questionsScreen), findsNothing);
    expect(repository.createdInputs, hasLength(1));
    expect(
      repository.createdInputs.single.message,
      'What should I focus on today?',
    );
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.conversationList);
    expect(auth.state.paymentState, isNotNull);
    final pages = find.byKey(HomeKey.content);
    expect(pages, findsOneWidget);
    expect(
      tester.widget<PageView>(pages).controller!.page,
      AppBottomNavDestination.ask.index,
    );
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    expect(
      find.byKey(ConversationDetailKey.locationPermissionGate),
      findsNothing,
    );
    expect(find.byKey(ConversationComposeKey.askQuestionField), findsOneWidget);
    await tester.enterText(
      find.byKey(ConversationComposeKey.askQuestionField),
      'What should I focus on tomorrow?',
    );
    await tester.pump();
    expect(
      find.byKey(ConversationComposeKey.askSend).hitTestable(),
      findsOneWidget,
    );
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    await tester.tap(find.byKey(ConversationComposeKey.askSend));
    await tester.pumpAndSettle();
    expect(repository.createdInputs, hasLength(2));
    expect(
      repository.createdInputs.last.message,
      'What should I focus on tomorrow?',
    );
    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ConversationComposeKey.askHistory));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('direct empty History Back reconstructs the Ask landing', (
    tester,
  ) async {
    await sl.reset();
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    addTearDown(sl.reset);
    final auth = _TestAuthBloc();
    final router = buildAppRouter(auth);
    addTearDown(auth.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, auth));
    auth.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();
    router.go(Routes.conversationHistory);
    await tester.pumpAndSettle();
    expect(router.canPop(), isFalse);
    expect(find.byKey(ConversationListKey.emptyIllustration), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.topics), findsNothing);
    expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
    await tester.tap(find.byKey(ConversationListKey.backButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.conversationList);
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    expect(find.byKey(ConversationDetailKey.screen), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Questions selection waits for permission then automatically submits once',
    (tester) async {
      await sl.reset();
      _registerNotificationBadgeCubit();
      _registerConversationListBloc();
      final repository = _EmptyConversationRepository(acceptCreates: true);
      final location = FakeLocationManager(
        testCoordinate(),
        LocationPermissionState.deniedForever,
      );
      _registerConversationDetailBloc(
        repository: repository,
        location: location,
      );
      addTearDown(sl.reset);
      final auth = _TestAuthBloc();
      final router = buildAppRouter(auth);
      addTearDown(auth.close);
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerHarness(router, auth));
      auth.setState(
        const AuthState.authenticated(
          _user,
          paymentState: _readyConversationEntitlement,
        ),
      );
      await tester.pumpAndSettle();
      router.go(Routes.conversationList);
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(ConversationComposeKey.askSuggestions),
      );
      await tester.tap(find.byKey(ConversationComposeKey.askSuggestions));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationQuestions);
      expect(
        find.byKey(ConversationComposeKey.questionsScreen),
        findsOneWidget,
      );
      expect(find.byKey(ConversationComposeKey.questionField), findsNothing);
      final suggestion = find.byKey(
        ConversationComposeKey.suggestion('general.weeklyTheme'),
      );
      await tester.tap(suggestion);
      await tester.tap(suggestion);
      await tester.pumpAndSettle();
      expect(repository.createdInputs, isEmpty);
      expect(
        find.byKey(ConversationDetailKey.locationPermissionAction),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(ConversationDetailKey.locationPermissionAction),
      );
      await tester.pumpAndSettle();
      expect(location.openSettingsCalls, 1);
      location.permission = LocationPermissionState.whileInUse;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(repository.createdInputs, hasLength(1));
      router.pop();
      await tester.pumpAndSettle();
      expect(
        router.state.uri.path,
        Routes.conversationQuestions,
        reason: 'one Back must remove the only draft route',
      );
      expect(
        find.byKey(ConversationComposeKey.questionsScreen),
        findsOneWidget,
      );
      await tester.tap(find.byKey(ConversationComposeKey.questionsBack));
      await tester.pumpAndSettle();
      expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('journal detail without its entry redirects to the gate', (
    tester,
  ) async {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    final context = await _buildContext(tester);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    authBloc.setState(const AuthState.authenticated(_user));

    // The detail screen renders the entry handed to it via `extra` and never
    // re-fetches (Q-5). A deep link or a state restore arrives with no
    // `extra` at all, and the builder's cast would throw — so the route
    // carries its own redirect. `_redirectFor` only runs the router's
    // TOP-level redirect, so read this route's own redirect directly.
    final shell = _shellContaining(router, Routes.journalDetail);
    final detail = shell.routes.whereType<GoRoute>().firstWhere(
      (route) => route.path == Routes.journalDetail,
    );
    final compose = shell.routes.whereType<GoRoute>().firstWhere(
      (route) => route.path == Routes.journalCompose,
    );

    expect(
      await detail.redirect!(context, _stateFor(router, Routes.journalDetail)),
      Routes.journalPin,
    );
    // Compose takes an OPTIONAL entry — arriving with no `extra` means "new
    // entry", a legitimate arrival that must not redirect.
    expect(compose.redirect, isNull);
  });

  test('keeps the journal list, detail, and compose in one shell flow', () {
    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    final shell = _shellContaining(router, Routes.journalDetail);
    final childPaths = shell.routes
        .whereType<GoRoute>()
        .map((route) => route.path)
        .toSet();

    expect(
      childPaths,
      containsAll(<String>[
        Routes.home,
        Routes.journalDetail,
        Routes.journalCompose,
      ]),
    );
  });

  testWidgets('exposes the conversation list BLoC to the detail route', (
    tester,
  ) async {
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    _registerConversationDetailBloc();
    addTearDown(() => sl.unregister<NotificationBadgeCubit>());
    addTearDown(() => sl.unregister<ConversationListBloc>());
    addTearDown(() => sl.unregister<ConversationDetailBloc>());

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    router.push(Routes.conversationDetailPath('conversation-1'));
    await tester.pumpAndSettle();

    // The detail route must resolve the list BLoC from its own ancestry, so a
    // completed generation can refresh the list while the user is still here.
    final detailContext = tester.element(
      find.byKey(ConversationDetailKey.screen),
    );
    expect(detailContext.read<ConversationListBloc>(), isNotNull);
  });

  testWidgets('opens a draft asked from a transit on its card and quote', (
    tester,
  ) async {
    // Siblings above leave the analytics seam bound; start clean.
    await sl.reset();
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    _registerConversationDetailBloc();
    addTearDown(sl.reset);

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    final transit = ConversationTransit(
      eventId: 'evt-mars-leo',
      title: 'A changing rhythm around marriage',
      planet: AstrologyPlanet.mars,
      occursAt: DateTime.utc(2026, 3, 12, 2, 41),
    );
    unawaited(
      router.push(
        Routes.conversationDraft,
        extra: ConversationDraftArgs(
          transit: transit,
          quote: 'Năng lượng của Sao Hỏa',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final state = tester
        .element(find.byKey(ConversationDetailKey.screen))
        .read<ConversationDetailBloc>()
        .state;
    expect(state.isDraft, isTrue);
    expect(state.transit, transit);
    expect(state.draftQuote, 'Năng lượng của Sao Hỏa');
  });

  testWidgets('opens a draft asked about a whole transit on its suggested '
      'question', (tester) async {
    await sl.reset();
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    _registerConversationDetailBloc();
    addTearDown(sl.reset);

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);

    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    unawaited(
      router.push(
        Routes.conversationDraft,
        extra: ConversationDraftArgs(
          transit: ConversationTransit(
            eventId: 'evt-mars-leo',
            title: 'Courage to finish what you started',
            planet: AstrologyPlanet.mars,
            occursAt: DateTime.utc(2026, 3, 12, 2, 41),
          ),
          question: 'What should I finish first?',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.byKey(ConversationComposeKey.questionField),
    );
    expect(field.controller?.text, 'What should I finish first?');
    expect(
      tester
          .element(find.byKey(ConversationDetailKey.screen))
          .read<ConversationDetailBloc>()
          .state
          .draftQuote,
      isNull,
    );
  });

  testWidgets('opens a prepared draft with its stored mode for explicit send', (
    tester,
  ) async {
    await sl.reset();
    _registerNotificationBadgeCubit();
    _registerConversationListBloc();
    final repository = _EmptyConversationRepository();
    _registerConversationDetailBloc(repository: repository);
    addTearDown(sl.reset);

    final authBloc = _TestAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(_routerHarness(router, authBloc));
    authBloc.setState(const AuthState.authenticated(_user));
    await tester.pumpAndSettle();

    unawaited(
      router.push(
        Routes.conversationDraft,
        extra: const ConversationDraftArgs(
          question: 'How can I prepare for my Guru period?',
          mode: AstrologyMode.vedic,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.createdInputs, isEmpty);
    final bloc = tester
        .element(find.byKey(ConversationDetailKey.screen))
        .read<ConversationDetailBloc>();
    bloc.add(
      const ConversationDetailEvent.messageSubmitted(
        'How can I prepare for my Guru period?',
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.createdInputs.single.mode, AstrologyMode.vedic);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'the settings routes compose the preferences bloc, one owned instance '
    'per route',
    (tester) async {
      // The screens used to resolve this inside their own build. The route
      // owning it is what lets each visit start from the user's stored
      // preference and be closed when the route is popped.
      // Siblings above tear down with `unregister`, leaving the analytics
      // seam bound; reset before registering, as the paywall tests do.
      await sl.reset();
      _registerNotificationBadgeCubit();
      var created = 0;
      sl.registerFactory<InterpretationPreferencesBloc>(() {
        created++;
        return InterpretationPreferencesBloc(
          _UnusedPreferencesRepository(),
          const NoopAnalyticsService(),
        );
      });
      addTearDown(sl.reset);

      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      await tester.pumpWidget(_routerHarness(router, authBloc));
      authBloc.setState(const AuthState.authenticated(_user));
      await tester.pumpAndSettle();
      expect(created, 0, reason: 'Home must not compose a settings bloc');

      router.push(Routes.settingReadingVoice);
      await tester.pumpAndSettle();
      expect(created, 1);

      router.pop();
      await tester.pumpAndSettle();
      router.push(Routes.settingReadingDepth);
      await tester.pumpAndSettle();

      expect(
        created,
        2,
        reason:
            'each route owns its own instance; a shared one would carry the '
            'previous screen half-changed selection into this one',
      );
    },
  );

  testWidgets(
    'reaches concrete rectification Q&A/swap session locations without '
    'bouncing to Home',
    (tester) async {
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      final context = await _buildContext(tester);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);

      authBloc.setState(const AuthState.authenticated(_user));

      expect(await _redirectFor(router, context, _rectificationQaPath), isNull);
      // The forward route from screening, which carries its args via
      // `extra` and so has no `:sessionId` segment.
      expect(
        await _redirectFor(router, context, Routes.rectificationQaStart),
        isNull,
      );
      expect(
        await _redirectFor(router, context, _rectificationSwapPath),
        isNull,
      );
      expect(
        await _redirectFor(router, context, '$_rectificationQaPath/extra'),
        Routes.home,
      );
      expect(
        await _redirectFor(router, context, '$_rectificationSwapPath/extra'),
        Routes.home,
      );
    },
  );
}

void lifeMapPriestQuestionRoutingTests() {
  group('Life Map Priest question routing', () {
    setUp(() {
      if (TestWidgetsFlutterBinding.instance is LiveTestWidgetsFlutterBinding) {
        return;
      }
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
      'Priest closes detail stack and waits for location before sending context',
      (tester) async {
        await sl.reset();
        _registerNotificationBadgeCubit();
        _registerConversationListBloc();
        final repository = _EmptyConversationRepository(acceptCreates: true);
        final location = FakeLocationManager(
          null,
          LocationPermissionState.deniedForever,
        );
        _registerConversationDetailBloc(
          repository: repository,
          location: location,
        );
        sl.registerFactory<LifeMapBasicInfoCubit>(
          () => LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository()),
        );
        addTearDown(sl.reset);
        final auth = _TestAuthBloc();
        final router = buildAppRouter(auth);
        addTearDown(auth.close);
        addTearDown(router.dispose);
        await tester.pumpWidget(_routerHarness(router, auth));
        auth.setState(
          const AuthState.authenticated(
            _user,
            paymentState: _readyConversationEntitlement,
          ),
        );
        await tester.pumpAndSettle();
        unawaited(
          router.push(Routes.lifeMapPlanetDetail, extra: _vedicSunDetail),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
        await tester.tap(find.byKey(ChartKey.planetAskPriest));
        await tester.pumpAndSettle();
        expect(repository.createdInputs, isEmpty);
        expect(
          find.byKey(ConversationDetailKey.locationPermissionAction),
          findsOneWidget,
        );
        expect(find.byKey(ChartKey.planetDetail), findsNothing);
        final draft = tester
            .element(find.byKey(ConversationDetailKey.screen))
            .read<ConversationDetailBloc>()
            .state;
        expect(draft.draftQuote, contains('Magha'));
        await tester.tap(
          find.byKey(ConversationDetailKey.locationPermissionAction),
        );
        await tester.pumpAndSettle();
        expect(location.openSettingsCalls, 1);
        location.permission = LocationPermissionState.whileInUse;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(repository.createdInputs, hasLength(1));
        expect(repository.createdInputs.single.quote, draft.draftQuote);
        router.pop();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, Routes.conversationList);
        expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
        expect(
          tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
          2,
        );
        expect(find.byKey(ConversationComposeKey.askHistory), findsOneWidget);
        expect(router.canPop(), isFalse);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('planet detail validates its snapshot and submits once', (
      tester,
    ) async {
      await sl.reset();
      _registerNotificationBadgeCubit();
      _registerConversationListBloc();
      final repository = _EmptyConversationRepository(acceptCreates: true);
      _registerConversationDetailBloc(repository: repository);
      final basicInfo = FakeLifeMapBasicInfoRepository();
      sl.registerFactory<LifeMapBasicInfoCubit>(
        () => LifeMapBasicInfoCubit(basicInfo),
      );
      addTearDown(sl.reset);
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _routerHarness(router, authBloc, locale: const Locale('vi')),
      );
      authBloc.setState(
        const AuthState.authenticated(
          _user,
          paymentState: _readyConversationEntitlement,
        ),
      );
      await tester.pumpAndSettle();
      unawaited(router.push(Routes.lifeMapPlanetDetail));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.lifeMapPlanetDetail);
      expect(find.byKey(ChartKey.planetDetail), findsNothing);
      expect(basicInfo.planetCalls, isEmpty);
      expect(tester.takeException(), isNull);
      router.pop();
      await tester.pumpAndSettle();
      unawaited(
        router.push(Routes.lifeMapPlanetDetail, extra: _vedicSunDetail),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.planetDetail), findsOneWidget);
      expect(basicInfo.planetCalls, [AstrologyMode.vedic]);
      await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
      await tester.tap(find.byKey(ChartKey.planetAskPriest));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
      final detailState = tester
          .element(find.byKey(ConversationDetailKey.screen))
          .read<ConversationDetailBloc>()
          .state;
      expect(detailState.isDraft, isFalse);
      expect(detailState.conversationId, 'life-map-conversation');
      expect(
        find.byKey(ConversationDetailKey.messageRow('life-map-question')),
        findsOneWidget,
      );
      expect(repository.createdInputs, hasLength(1));
      final input = repository.createdInputs.single;
      expect(input.mode, AstrologyMode.vedic);
      expect(input.message, _vedicSunQuestionVi);
      expect(input.quote, isNotNull);
      expect(input.quote, contains('Mặt Trời'));
      expect(input.quote, contains('Simha'));
      expect(input.quote, contains('9'));
      expect(input.quote, contains('Nakshatra'));
      expect(input.quote, contains('Magha'));
      expect(input.quote, contains('Pada 2'));
      expect(input.quote, isNot(contains('?')));
      expect(input.quote!.length, lessThanOrEqualTo(500));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(repository.createdInputs, hasLength(1));
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationList);
      expect(find.byKey(ChartKey.planetDetail), findsNothing);
      expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
      expect(router.canPop(), isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('house detail opens the real draft and submits once', (
      tester,
    ) async {
      await sl.reset();
      _registerNotificationBadgeCubit();
      _registerConversationListBloc();
      final repository = _EmptyConversationRepository(acceptCreates: true);
      _registerConversationDetailBloc(repository: repository);
      sl.registerFactory<LifeMapBasicInfoCubit>(
        () => LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository()),
      );
      addTearDown(sl.reset);
      final authBloc = _TestAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _routerHarness(router, authBloc, locale: const Locale('vi')),
      );
      authBloc.setState(
        const AuthState.authenticated(
          _user,
          paymentState: _readyConversationEntitlement,
        ),
      );
      await tester.pumpAndSettle();
      unawaited(router.push(Routes.lifeMapHouseDetail));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.lifeMapHouseDetail);
      expect(find.byKey(ChartKey.houseDetail), findsNothing);
      expect(tester.takeException(), isNull);
      router.pop();
      await tester.pumpAndSettle();
      unawaited(
        router.push(Routes.lifeMapHouseDetail, extra: _westernHouseDetail),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.houseDetail), findsOneWidget);
      await tester.ensureVisible(find.byKey(ChartKey.houseAskPriest));
      await tester.tap(find.byKey(ChartKey.houseAskPriest));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationDraft);
      expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
      final detailState = tester
          .element(find.byKey(ConversationDetailKey.screen))
          .read<ConversationDetailBloc>()
          .state;
      expect(detailState.isDraft, isFalse);
      expect(detailState.conversationId, 'life-map-conversation');
      expect(
        find.byKey(ConversationDetailKey.messageRow('life-map-question')),
        findsOneWidget,
      );
      expect(repository.createdInputs, hasLength(1));
      final input = repository.createdInputs.single;
      expect(input.mode, AstrologyMode.western);
      expect(
        input.message,
        'Nhà 8 ở cung Ma Kết có các hành tinh Sao Kim, Nút Bắc, '
        'Sao Diêm Vương đang làm nổi bật điều gì ở bản đồ sao của tôi?',
      );
      expect(input.quote, isNotNull);
      expect(input.quote, contains('Nhà 8'));
      expect(input.quote, contains('Ma Kết'));
      expect(input.quote, contains('Sao Kim, Nút Bắc, Sao Diêm Vương'));
      expect(input.quote, isNot(contains('?')));
      expect(input.quote!.length, lessThanOrEqualTo(500));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(repository.createdInputs, hasLength(1));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets(
      'Western node waits for entitlement and submits once after readiness',
      (tester) async {
        await sl.reset();
        _registerNotificationBadgeCubit();
        _registerConversationListBloc();
        final repository = _EmptyConversationRepository(acceptCreates: true);
        _registerConversationDetailBloc(repository: repository);
        sl.registerFactory<LifeMapBasicInfoCubit>(
          () => LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository()),
        );
        addTearDown(sl.reset);
        final authBloc = _TestAuthBloc();
        final router = buildAppRouter(authBloc);
        addTearDown(authBloc.close);
        addTearDown(router.dispose);
        await tester.pumpWidget(_routerHarness(router, authBloc));
        authBloc.setState(
          const AuthState.authenticated(_user, isRefreshingEntitlement: true),
        );
        await tester.pumpAndSettle();
        unawaited(
          router.push(
            Routes.lifeMapPlanetDetail,
            extra: const LifeMapPlanetDetail(
              mode: AstrologyMode.western,
              house: 2,
              planet: WesternPartnerChartPlanet(
                planet: AstrologyPlanet.rahu,
                sign: ZodiacSign.leo,
                degree: '3°',
                lunarMansion: 'Al-Zubana',
                mansionQuarter: 3,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
        await tester.tap(find.byKey(ChartKey.planetAskPriest));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, Routes.conversationDraft);
        expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
        expect(repository.createdInputs, isEmpty);
        final draftState = tester
            .element(find.byKey(ConversationDetailKey.screen))
            .read<ConversationDetailBloc>()
            .state;
        expect(draftState.isDraft, isTrue);
        const question =
            'How is North Node in Leo in House 2, at Lunar mansion '
            'Al-Zubana, Quarter 3, influencing my birth chart?';
        expect(
          tester
              .widget<TextField>(
                find.byKey(ConversationComposeKey.questionField),
              )
              .controller
              ?.text,
          question,
        );

        await tester.pump();
        expect(repository.createdInputs, isEmpty);
        authBloc.setState(
          const AuthState.authenticated(
            _user,
            paymentState: _readyConversationEntitlement,
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();
        expect(repository.createdInputs, hasLength(1));
        final input = repository.createdInputs.single;
        expect(input.mode, AstrologyMode.western);
        expect(input.message, question);
        expect(input.quote, contains('North Node'));
        expect(input.quote, contains('Leo'));
        expect(input.quote, contains('House 2'));
        expect(input.quote, contains('Lunar mansion Al-Zubana'));
        expect(input.quote, contains('Quarter 3'));
        expect(input.quote, isNot(contains('Nakshatra')));
        expect(input.quote, isNot(contains('Rahu')));
        expect(input.quote!.length, lessThanOrEqualTo(500));
        final detailState = tester
            .element(find.byKey(ConversationDetailKey.screen))
            .read<ConversationDetailBloc>()
            .state;
        expect(detailState.isDraft, isFalse);
        expect(detailState.conversationId, 'life-map-conversation');
        expect(
          find.byKey(ConversationDetailKey.messageRow('life-map-question')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<TextField>(
                find.byKey(ConversationComposeKey.questionField),
              )
              .controller
              ?.text,
          isEmpty,
        );

        authBloc.setState(
          const AuthState.authenticated(
            _user,
            paymentState: _readyConversationEntitlement,
            isRefreshingEntitlement: true,
          ),
        );
        await tester.pumpAndSettle();
        authBloc.setState(
          const AuthState.authenticated(
            _user,
            paymentState: _readyConversationEntitlement,
          ),
        );
        await tester.pumpAndSettle();
        expect(repository.createdInputs, hasLength(1));
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'draft keeps automatic submission through an intermediate entitlement refresh',
      (tester) async {
        await sl.reset();
        _registerNotificationBadgeCubit();
        _registerConversationListBloc();
        final repository = _EmptyConversationRepository(acceptCreates: true);
        _registerConversationDetailBloc(repository: repository);
        sl.registerFactory<LifeMapBasicInfoCubit>(
          () => LifeMapBasicInfoCubit(FakeLifeMapBasicInfoRepository()),
        );
        addTearDown(sl.reset);
        final authBloc = _QuietAuthBloc();
        final router = buildAppRouter(authBloc);
        addTearDown(authBloc.close);
        addTearDown(router.dispose);
        await tester.pumpWidget(
          _routerHarness(router, authBloc, locale: const Locale('vi')),
        );
        authBloc.setState(const AuthState.authenticated(_user));
        await tester.pumpAndSettle();
        unawaited(
          router.push(Routes.lifeMapPlanetDetail, extra: _vedicSunDetail),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(ChartKey.planetAskPriest));
        await tester.tap(find.byKey(ChartKey.planetAskPriest));
        await tester.pumpAndSettle();
        final beforeContext = tester.element(
          find.byKey(ConversationDetailKey.screen),
        );
        final before = GoRouterState.of(beforeContext);
        expect(GoRouter.of(beforeContext), same(router));
        expect(before.uri.path, Routes.conversationDraft);
        expect(before.extra, isA<ConversationDraftArgs>());
        final args = before.extra! as ConversationDraftArgs;
        expect(args.submitImmediately, isTrue);
        expect(args.question, _vedicSunQuestionVi);
        expect(repository.createdInputs, isEmpty);

        authBloc.setState(
          const AuthState.authenticated(
            _user,
            paymentState: _readyConversationEntitlement,
            isRefreshingEntitlement: true,
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();
        expect(repository.createdInputs, isEmpty);
        authBloc.setState(
          const AuthState.authenticated(
            _user,
            paymentState: _readyConversationEntitlement,
          ),
        );
        await tester.pump();
        await tester.pumpAndSettle();
        expect(router.state.uri.path, Routes.conversationDraft);
        expect(repository.createdInputs, hasLength(1));
        final input = repository.createdInputs.single;
        expect(input.message, _vedicSunQuestionVi);
        expect(input.mode, AstrologyMode.vedic);
        expect(input.quote, args.quote);
        expect(input.quote, isNotNull);
        final detailState = tester
            .element(find.byKey(ConversationDetailKey.screen))
            .read<ConversationDetailBloc>()
            .state;
        expect(detailState.isDraft, isFalse);
        expect(detailState.conversationId, 'life-map-conversation');
        expect(
          find.byKey(ConversationDetailKey.messageRow('life-map-question')),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(repository.createdInputs, hasLength(1));
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });
}

const _readyConversationEntitlement = PaymentStateSnapshotEntity(
  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
  conversationQuota: ConversationQuotaEntity(remaining: 3, limit: 3),
);

const _vedicSunDetail = LifeMapPlanetDetail(
  mode: AstrologyMode.vedic,
  house: 9,
  planet: VedicPartnerChartPlanet(
    planet: AstrologyPlanet.sun,
    sign: ZodiacSign.leo,
    degree: '12°10′',
    nakshatra: 'Magha',
    pada: 2,
  ),
);

final _vedicSunQuestionVi = lookupAppLocalizations(const Locale('vi'))
    .planetDetailAskPriestQuestion(
      'Mặt Trời',
      'Simha',
      'Nhà 9',
      'Nakshatra Magha (Vương quyền & Tổ tiên)',
      'Pada 2',
    );

const _westernHouseDetail = LifeMapHouseDetail(
  mode: AstrologyMode.western,
  number: 8,
  sign: ZodiacSign.capricorn,
  planets: [
    WesternPartnerChartPlanet(planet: AstrologyPlanet.venus),
    WesternPartnerChartPlanet(planet: AstrologyPlanet.rahu),
    WesternPartnerChartPlanet(planet: AstrologyPlanet.pluto),
  ],
);

ShellRoute _shellContaining(GoRouter router, String path) =>
    router.configuration.routes.whereType<ShellRoute>().singleWhere(
      (shell) =>
          shell.routes.whereType<GoRoute>().any((route) => route.path == path),
    );

const _legacyAskReadReplyLocation = '/ask-read-reply/turn-1';
const _conversationListPath = '/conversations';
const _conversationDraftPath = '/conversations/new';
const _legacyAskLetterListPath = '/ask-letters';
const _legacyAskPriestPath = '/ask-the-priest';
const _rectificationQaPath = '/rectification/qa/session-1';
const _rectificationSwapPath = Routes.rectificationSwap;

Widget _routerHarness(
  GoRouter router,
  AuthBloc authBloc, {
  Locale locale = const Locale('en'),
}) {
  if (!sl.isRegistered<JournalGateBloc>()) {
    sl.registerFactory<JournalGateBloc>(
      () => JournalGateBloc(
        sl<IJournalRepository>(),
        _UnusedSocialAuthService(),
        authBloc,
        const NoopAnalyticsService(),
      ),
    );
  }
  return BlocProvider<AuthBloc>.value(
    value: authBloc,
    child: ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
}

Future<BuildContext> _buildContext(WidgetTester tester) async {
  late BuildContext buildContext;

  await tester.pumpWidget(
    Builder(
      builder: (context) {
        buildContext = context;
        return const SizedBox.shrink();
      },
    ),
  );

  return buildContext;
}

/// A [GoRouterState] for [location] carrying no `extra`, as a deep link or a
/// state restore produces.
GoRouterState _stateFor(GoRouter router, String location) => GoRouterState(
  router.configuration,
  uri: Uri.parse(location),
  matchedLocation: location,
  fullPath: location,
  pathParameters: const <String, String>{},
  pageKey: ValueKey<String>(location),
);

Future<String?> _redirectFor(
  GoRouter router,
  BuildContext context,
  String location,
) async {
  return router.configuration.topRedirect(
    context,
    GoRouterState(
      router.configuration,
      uri: Uri.parse(location),
      matchedLocation: location,
      fullPath: location,
      pathParameters: const <String, String>{},
      pageKey: ValueKey<String>(location),
    ),
  );
}

void _registerNotificationBadgeCubit() {
  sl.registerSingleton<IFilmRepository>(InertFilmRepository());
  sl.registerSingleton<IFilmSkyRepository>(InertFilmSkyRepository());
  sl.registerSingleton<IFilmUpcomingRepository>(InertFilmUpcomingRepository());
  sl.registerSingleton<AppLanguageManager>(testLanguageManager('en'));
  sl.registerSingleton<IConversationRepository>(_EmptyConversationRepository());
  sl.registerSingleton<ILocationManager>(FakeLocationManager(testCoordinate()));
  final home = homeDependenciesFixture(
    journalRepository: InertJournalRepository(),
  );
  sl.registerFactory<CalendarMuhurtaCubit>(home.createCalendarMuhurta);
  sl.registerFactory<CalendarMonthCubit>(home.createCalendarMonth);
  sl.registerFactory<LifeMapChartBloc>(home.createLifeMapChart);
  sl.registerFactory<SynastryWorkflowBloc>(home.createSynastryWorkflow);
  sl.registerFactory<AddressSearchBloc>(home.createAddressSearch);
  sl.registerFactory<UserProfileBloc>(home.createUserProfile);
  // The Aha-moment route resolves the analytics seam to report Sheet 1 #6.
  sl.registerLazySingleton<IAnalyticsService>(NoopAnalyticsService.new);
  sl.registerLazySingleton<EventTrackingManager>(
    () => EventTrackingManager(sl<IAnalyticsService>()),
  );
  sl.registerFactory<NotificationBadgeCubit>(
    () => NotificationBadgeCubit(_UnreadNotificationRepository()),
  );
  sl.registerFactory<NotificationStatusCubit>(
    () => NotificationStatusCubit(
      _GrantedNotificationPermissionManager(),
      _UnreadNotificationRepository(),
    ),
  );
  // Home's rectification CTA resolves its own cubit, so every route test
  // that lands on Home needs one bound — the card is built as soon as the
  // Home tab mounts, before any tap.
  sl.registerFactory<RectificationEntryCubit>(
    () => RectificationEntryCubit(FakeRectificationRepository()),
  );
  sl.registerFactory<HomeUpcomingTransitsCubit>(
    () => HomeUpcomingTransitsCubit(
      FakeTransitRepository(),
      FakeUpcomingTransitCache(),
    ),
  );
  sl.registerFactoryParam<
    InterpretationDeepDiveBloc,
    InterpretationDomain,
    void
  >(
    (domain, _) => InterpretationDeepDiveBloc(
      _RouterInterpretationRepository(),
      domain,
      const NoopAnalyticsService(),
    ),
  );
  sl.registerFactory<SynastryLettersBloc>(
    () => SynastryLettersBloc(_EmptySynastryRepository()),
  );
  // Home's route boundary resolves the journal lease holder when it composes
  // the shell's dependencies, rather than leaving the widget to reach for it
  // on the first journal tap.
  sl.registerLazySingleton<IJournalRepository>(InertJournalRepository.new);
  sl.registerFactory<JournalListBloc>(
    () => JournalListBloc(sl<IJournalRepository>()),
  );
}

Future<void> _selectSidebar(
  WidgetTester tester,
  AppBottomNavDestination destination,
) async {
  await tester.tap(find.byKey(HomeKey.openSidebar));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(HomeKey.sidebarDestination(destination.name)));
  await tester.pumpAndSettle();
}

final class _RouterInterpretationRepository
    implements IInterpretationRepository {
  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => Future.error(StateError('No interpretation requested in router tests'));

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => const Stream.empty();
}

void _registerConversationListBloc({IConversationRepository? repository}) {
  sl.registerFactoryParam<ConversationListBloc, String, void>(
    (ownerUserId, _) => ConversationListBloc(
      repository ?? _EmptyConversationRepository(),
      _EmptyConversationCache(),
      ownerUserId,
    ),
  );
}

void _registerConversationDetailBloc({
  IConversationRepository? repository,
  FakeLocationManager? location,
}) {
  sl.registerFactoryParam<ConversationDetailBloc, String, void>(
    (ownerUserId, _) => ConversationDetailBloc(
      repository ?? _EmptyConversationRepository(),
      _EmptyConversationCache(),
      location ?? FakeLocationManager(),
      testLanguageManager(),
      _Ids(),
      EventTrackingManager(const NoopAnalyticsService()),
      ownerUserId,
    ),
  );
}

final class _EmptyConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  _EmptyConversationRepository({this.acceptCreates = false});

  final bool acceptCreates;
  Completer<ConversationPage>? pendingHistory;
  final createdInputs = <CreateConversationInput>[];

  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => pendingHistory != null
      ? pendingHistory!.future
      : const ConversationPage(
          conversations: [],
          endCursor: null,
          hasNextPage: false,
        );

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) {
    createdInputs.add(input);
    if (!acceptCreates) throw UnimplementedError();
    return Future.value(
      const SendMessageResult(
        conversationId: 'life-map-conversation',
        userMessageId: 'life-map-question',
        assistantMessageId: 'life-map-answer',
        generationStatus: ConversationGenerationStatus.completed,
        latestEventSequence: 1,
      ),
    );
  }

  @override
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) async => ConversationDetail(
    id: conversationId,
    title: 'Morning guidance',
    settings: ConversationSettings(
      mode: acceptCreates && createdInputs.isNotEmpty
          ? createdInputs.single.mode
          : AstrologyMode.western,
      personaId: ConversationPersona.digitalSoulmate,
      language: ConversationLanguage.en,
    ),
    messages: ConversationMessagePage(
      messages: acceptCreates && createdInputs.isNotEmpty
          ? [
              ConversationMessage(
                id: 'life-map-question',
                role: ConversationMessageRole.user,
                content: createdInputs.single.message,
                quote: createdInputs.single.quote,
                clientMessageId: createdInputs.single.clientMessageId,
                status: ConversationMessageStatus.completed,
                isComplete: true,
                createdAt: DateTime.utc(2026, 9, 16),
                latestEventSequence: 0,
              ),
              ConversationMessage(
                id: 'life-map-answer',
                role: ConversationMessageRole.assistant,
                content: 'Your chart question has been received.',
                replyToMessageId: 'life-map-question',
                status: ConversationMessageStatus.completed,
                isComplete: true,
                createdAt: DateTime.utc(2026, 9, 16),
                latestEventSequence: 1,
              ),
            ]
          : [],
      startCursor: null,
      endCursor: null,
      hasNextPage: false,
      hasPreviousPage: false,
    ),
    lastMessageAt: DateTime.utc(2026, 9, 16),
    createdAt: DateTime.utc(2026, 9, 16),
  );

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async {}
}

final class _Ids implements IClientMessageIdGenerator {
  @override
  String generate() => '550e8400-e29b-41d4-a716-446655440000';
}

final class _EmptyConversationCache implements IConversationCache {
  @override
  Future<void> clearOwner({required String ownerUserId}) async {}

  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => null;

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => const [];

  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}

  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {}
}

const _redirectCases = <_RedirectCase>[
  _RedirectCase(AuthState.initial(), Routes.home, Routes.splash),
  _RedirectCase(AuthState.loading(), Routes.login, Routes.splash),
  _RedirectCase(AuthState.authenticated(_user), Routes.home, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.birthChart, null),
  _RedirectCase(AuthState.unauthenticated(), Routes.birthChart, Routes.login),
  _RedirectCase(AuthState.authenticated(_user), Routes.conversationDraft, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.paywall, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.componentAudit, null),
  _RedirectCase(AuthState.authenticated(_user), Routes.rectification, null),
  _RedirectCase(
    AuthState.authenticated(_user),
    Routes.onboarding,
    Routes.birthChart,
  ),
  _RedirectCase(AuthState.unauthenticated(), Routes.onboarding, Routes.login),
  _RedirectCase(AuthState.unauthenticated(), Routes.login, null),
  _RedirectCase(AuthState.unauthenticated(), Routes.componentAudit, null),
  _RedirectCase(AuthState.unauthenticated(), Routes.home, Routes.login),
];

const _user = UserEntity(
  id: 'user-id',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
);

const _proUser = UserEntity(
  id: 'pro-user-id',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  plan: PaymentPlan.pro,
);

const _onboardingUser = UserEntity(
  id: 'onboarding-user-id',
  isNewUser: true,
  hasCompletedOnboarding: false,
  language: 'en',
);

final class _RedirectCase {
  const _RedirectCase(this.authState, this.location, this.expectedRedirect);

  final AuthState authState;
  final String location;
  final String? expectedRedirect;
}

void registerLogoutJourney({
  Future<void> Function(WidgetTester, String)? capture,
}) {
  for (final remoteFails in [false, true]) {
    testWidgets(
      'Profile logout clears the session and paints sampled transition frames (remote failure: $remoteFails)',
      (tester) async {
        await sl.reset();
        _registerNotificationBadgeCubit();
        _registerConversationListBloc();
        sl.registerFactory<LoginBloc>(
          () => LoginBloc(
            _UnusedSocialAuthService(),
            _UnusedAuthRepository(),
            const NoopAnalyticsService(),
          ),
        );
        addTearDown(sl.reset);
        final storage = _LogoutStore();
        final session = LocalAuthSessionStore(storage);
        await session.save(
          accessToken: 'fixture-access',
          refreshToken: 'fixture-refresh',
          user: _user,
        );
        final remote = _LogoutRepository();
        final provider = _LogoutProvider();
        final push = _LogoutPush();
        final cache = _LogoutCache();
        final auth = AuthBloc(
          remote,
          session,
          _LogoutUserRepository(),
          _UnusedPaymentRepository(),
          socialAuthService: provider,
          pushNotificationService: push,
          conversationCache: cache,
        );
        addTearDown(auth.close);
        addTearDown(() async {
          for (final pending in [
            remote.completed,
            push.completed,
            provider.completed,
            cache.completed,
          ]) {
            if (!pending.isCompleted) pending.complete();
          }
          await tester.pump(const Duration(seconds: 3));
        });
        auth.add(const AuthEvent.loginSucceeded(_user));
        await tester.runAsync(
          () => auth.stream.firstWhere((state) => state is AuthAuthenticated),
        );
        final router = buildAppRouter(auth);
        addTearDown(router.dispose);
        final language = AppLanguageBloc(storage);
        addTearDown(language.close);
        // Establish the journal route lifetime used by the production shell.
        _routerHarness(router, auth);
        await tester.pumpWidget(
          AstaraApp(
            authBloc: auth,
            appLanguageBloc: language,
            appLanguageManager: sl<AppLanguageManager>(),
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();
        await _selectSidebar(tester, AppBottomNavDestination.profile);
        await tester.ensureVisible(find.byKey(NavProfileKey.logoutTile));
        await tester.tap(find.byKey(NavProfileKey.logoutTile));
        await tester.pumpAndSettle();
        await capture?.call(tester, 'before-confirm');
        expect(
          find.byKey(NavProfileKey.logoutClose).hitTestable(),
          findsOneWidget,
        );
        await tester.tap(find.byKey(NavProfileKey.logoutConfirm));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          find.byKey(NavProfileKey.logoutConfirm),
          findsNothing,
          reason:
              'Confirmation must close before loading adds another modal barrier',
        );
        expect(auth.state.logoutStatus, AppBlocStatus.loading);
        expect(push.calls, 1);
        expect(remote.calls, 0);
        expect(await session.hasSession(), isTrue);
        await capture?.call(tester, 'unregister-pending-before-logout');
        push.completed.complete();
        await tester.pump();
        await tester.pump();
        expect(remote.calls, 1);
        if (remoteFails) {
          remote.completed.completeError(
            const AppFailure(AppFailureReason.unknown),
          );
        } else {
          remote.completed.complete();
        }
        await tester.pump();
        await tester.pump();
        expect(provider.calls, 1);
        expect(await session.hasSession(), isFalse);
        await capture?.call(tester, 'after-http200-provider-pending');
        provider.completed.complete();
        await tester.pump();
        await tester.pump();
        expect(cache.owners, [_user.id]);
        expect(await session.hasSession(), isFalse);
        await capture?.call(tester, 'after-http200-cache-pending');
        cache.completed.complete();
        for (var frame = 0; frame < 24; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          await capture?.call(
            tester,
            'transition-${frame.toString().padLeft(2, '0')}',
          );
        }
        await tester.pump(const Duration(seconds: 3));
        expect(auth.state, isA<AuthUnauthenticated>());
        expect(router.state.uri.path, Routes.login);
        expect(find.byKey(LoginKey.content), findsOneWidget);
        expect(await session.hasSession(), isFalse);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}

void registerProfileAccountSettingsJourney({
  Future<void> Function(String state)? capture,
}) {
  testWidgets(
    'Profile is the account deletion entry point and retains a failed session',
    (tester) async {
      await sl.reset();
      _registerNotificationBadgeCubit();
      _registerConversationListBloc();
      sl.registerFactory<LoginBloc>(
        () => LoginBloc(
          _UnusedSocialAuthService(),
          _UnusedAuthRepository(),
          const NoopAnalyticsService(),
        ),
      );
      addTearDown(sl.reset);
      final storage = _LogoutStore();
      final session = LocalAuthSessionStore(storage);
      final user = _user.copyWith(language: 'vi');
      await session.save(
        accessToken: 'fixture-access',
        refreshToken: 'fixture-refresh',
        user: user,
      );
      final requests = <Completer<void>>[];
      final auth = AuthBloc(
        _UnusedAuthRepository(),
        session,
        _LogoutUserRepository(
          onDelete: () {
            final request = Completer<void>();
            requests.add(request);
            return request.future;
          },
        ),
        _UnusedPaymentRepository(),
      );
      addTearDown(auth.close);
      addTearDown(() {
        for (final request in requests) {
          if (!request.isCompleted) request.complete();
        }
        AppLoadingDialog.dismiss();
      });
      auth.add(AuthEvent.loginSucceeded(user));
      await tester.runAsync(
        () => auth.stream.firstWhere((state) => state is AuthAuthenticated),
      );
      final language = AppLanguageBloc(storage)
        ..emit(const AppLanguageState.ready('vi'));
      addTearDown(language.close);
      final router = buildAppRouter(auth);
      addTearDown(router.dispose);
      _routerHarness(router, auth);
      await tester.pumpWidget(
        AstaraApp(
          authBloc: auth,
          appLanguageBloc: language,
          appLanguageManager: sl<AppLanguageManager>(),
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      final previousVersion = AppUtils.appVersion;
      AppUtils.appVersion = '2.3.4.56';
      addTearDown(() => AppUtils.appVersion = previousVersion);
      await tester.tap(find.byKey(HomeKey.openSidebar));
      await tester.pumpAndSettle();
      final version = find.byKey(HomeKey.sidebarVersion);
      await tester.ensureVisible(version);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(version).data, startsWith('v'));
      await capture?.call('sidebar-open');
      final sidebarDelete = find.byKey(HomeKey.sidebarDeleteAccount);
      final hasSidebarDelete = sidebarDelete.evaluate().isNotEmpty;
      await tester.tap(
        find.byKey(
          HomeKey.sidebarDestination(AppBottomNavDestination.profile.name),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(NavProfileKey.scrollView),
        const Offset(0, -650),
      );
      await tester.pumpAndSettle();
      await capture?.call('profile-footer');

      expect(hasSidebarDelete, isFalse);
      expect(find.byKey(NavProfileKey.journalPinTile), findsNothing);
      expect(find.byKey(NavProfileKey.astrologySystemTile), findsNothing);
      final item = find.byKey(NavProfileKey.deleteAccountTitle);

      Future<void> openConfirmation() async {
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pumpAndSettle();
        expect(find.byKey(NavProfileKey.deleteAccountDialog), findsOneWidget);
      }

      await openConfirmation();
      await capture?.call('profile-delete-confirmation');
      await tester.tap(find.byKey(NavProfileKey.deleteAccountClose));
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      expect(await session.hasSession(), isTrue);

      final confirm = find.byKey(NavProfileKey.deleteAccountConfirm);
      await openConfirmation();
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(requests, hasLength(1));
      expect(AppLoadingDialog.isShowing, isTrue);
      expect(find.byKey(NavProfileKey.deleteAccountDialog), findsNothing);
      requests.single.completeError(const AppFailure(AppFailureReason.network));
      await tester.pumpAndSettle();
      expect(AppLoadingDialog.isShowing, isFalse);
      expect(await session.hasSession(), isTrue);
      expect(find.byKey(AppToastKey.message), findsOneWidget);
      expect(item.hitTestable(), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await openConfirmation();
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump();
      expect(requests, hasLength(2));
      requests.last.complete();
      await tester.pumpAndSettle();
      expect(AppLoadingDialog.isShowing, isFalse);
      expect(await session.hasSession(), isFalse);
      expect(router.state.uri.path, Routes.login);
      expect(find.byKey(LoginKey.content), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

final class _LogoutUserRepository implements IUserRepository {
  _LogoutUserRepository({this.onDelete});

  final Future<void> Function()? onDelete;

  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> fetchMe() async => _user;
  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) async => _user;
  @override
  Future<void> deleteAccount() =>
      onDelete?.call() ?? (throw UnimplementedError());
}

final class _LogoutStore implements SecureStore {
  final values = <String, String>{};
  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

final class _LogoutRepository implements IAuthRepository {
  final completed = Completer<void>();
  int calls = 0;
  @override
  Future<void> logout() {
    calls++;
    return completed.future;
  }

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();
}

final class _LogoutCache implements IConversationCache {
  final completed = Completer<void>();
  final owners = <String>[];
  @override
  Future<void> clearOwner({required String ownerUserId}) {
    owners.add(ownerUserId);
    return completed.future;
  }

  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _LogoutPush implements PushNotificationService {
  final completed = Completer<void>();
  int calls = 0;
  @override
  Future<void> registerCurrentToken() async {}
  @override
  Future<void> unregisterCurrentToken() {
    calls++;
    return completed.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _LogoutProvider implements ISocialAuthService {
  final completed = Completer<void>();
  int calls = 0;
  @override
  Future<void> signOut() {
    calls++;
    return completed.future;
  }

  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();
}

final class _QuietAuthBloc extends AuthBloc {
  _QuietAuthBloc()
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_InMemorySecureStore()),
        _UnusedUserRepository(),
        _UnusedPaymentRepository(),
      );

  @override
  void add(AuthEvent event) {}

  void setState(AuthState state) => emit(state);
}

final class _TestAuthBloc extends AuthBloc {
  _TestAuthBloc({IPaymentRepository? paymentRepository})
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_InMemorySecureStore()),
        _UnusedUserRepository(),
        paymentRepository ?? _UnusedPaymentRepository(),
      );

  void setState(AuthState state) => emit(state);
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();
}

final class _UnusedPreferencesRepository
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

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();
  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();
  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _UnreadNotificationRepository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
}

final class _GrantedNotificationPermissionManager
    implements INotificationPermissionManager {
  @override
  Future<NotificationPermissionState> getNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async =>
      NotificationPermissionState.authorized;
}

final class _EmptySynastryRepository implements ISynastryRepository {
  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      const SynastryTurnPage(turns: [], hasNextPage: false);

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}

final class _AvailableAskPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      _readyConversationEntitlement;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  // Reaching an entitlement-gated route refreshes the snapshot, so this one
  // operation has to answer rather than fail the test.
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      );

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}

final class _TestPaywallBloc extends PaywallBloc {
  _TestPaywallBloc()
    : super(
        _TestIapService(),
        _UnusedPaymentRepository(),
        const NoopAnalyticsService(),
      );
}

final class _TestIapService implements IIapService {
  @override
  Future<List<IapProduct>> queryProducts() async => [
    for (final productId in StoreProductId.values)
      IapProduct(
        productId: productId,
        title: productId.wireValue,
        priceDisplay: '\$0.00',
      ),
  ];

  @override
  Stream<IapPurchase> get purchaseUpdates => const Stream.empty();

  @override
  Future<void> buy(IapProduct product) async {}

  @override
  Future<void> changeSubscription(IapProduct product) async {}

  @override
  Future<List<IapPurchase>> restorePurchases() async => const [];

  @override
  Future<void> completePurchase(IapPurchase purchase) async {}
}
