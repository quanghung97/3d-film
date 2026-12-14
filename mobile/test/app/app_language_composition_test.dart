import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/domain/transit/i_transit_repository.dart';
import 'package:astara/core/storage/owner_write_fence.dart';
import 'package:astara/domain/transit/i_upcoming_transit_cache.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_snapshot.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/common/widgets/loading/app_loading_dialog.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/app.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/core/notifications/push_message.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/presentation/app_language/keys/app_language_key.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_turn_page.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';

void main() {
  testWidgets(
    'account acknowledgement fences old-language cache writes before refreshing Home',
    (tester) async {
      final cache = _AcknowledgementCache();
      addTearDown(() {
        if (!cache.releaseOld.isCompleted) cache.releaseOld.complete();
      });
      var mounts = 0;
      final harness = await _RestartHarness.create(
        upcomingCache: cache,
        homeBuilder: (_) {
          final value = mounts++ == 0
              ? 'old-server-language'
              : 'confirmed-language';
          unawaited(
            cache.write(
              ownerUserId: 'test-user',
              mode: AstrologyMode.western,
              languageCode: 'en',
              transits: [],
              fetchedAt: DateTime.now(),
              contextKey: value,
            ),
          );
          return const SizedBox(key: HomeKey.screen);
        },
      );
      final push = _PushService();
      final navigation = _NavigationRecorder();
      addTearDown(push.close);
      await tester.pumpWidget(
        AstaraApp(
          authBloc: harness.authBloc,
          appLanguageBloc: harness.languageBloc,
          appLanguageManager: harness.manager,
          routerConfig: harness.router,
          pushNotificationService: push,
          notificationNavigationService: navigation,
        ),
      );
      await tester.pumpAndSettle();
      expect(cache.events, ['old-start']);
      harness.authBloc.acknowledge(AppLanguageChoice.en);
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.screen), findsNothing);
      expect(mounts, 1);
      const message = PushMessage(
        data: {
          'type': 'dasha-upcoming',
          'notificationId': 'ack-gap-notice',
          'recipientUserId': 'test-user',
        },
      );
      push.opened.add(message);
      await tester.pumpAndSettle();
      expect(navigation.followedPayloads, isEmpty);
      cache.releaseOld.complete();
      await tester.pumpAndSettle();
      expect(mounts, 2);
      expect(cache.value, 'confirmed-language');
      expect(cache.events, ['old-start', 'old-finish', 'clear', 'new-write']);
      expect(harness.manager.contentRevision, 1);
      expect(navigation.followedPayloads, [message.data]);
      push.opened.add(message);
      await tester.pumpAndSettle();
      expect(navigation.followedPayloads, hasLength(1));
      final revision = harness.authBloc.cacheSessionRevision;
      harness.authBloc.acknowledge(AppLanguageChoice.en);
      await tester.pumpAndSettle();
      expect(mounts, 2);
      expect(harness.authBloc.cacheSessionRevision, revision);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'old network completion after cache clear cannot enqueue a new stale write',
    (tester) async {
      final cache = _AcknowledgementCache();
      final repository = _DeferredTransitRepository();
      final controllers = <HomeUpcomingTransitsCubit>[];
      late _RestartHarness harness;
      harness = await _RestartHarness.create(
        upcomingCache: cache,
        homeBuilder: (_) => BlocProvider<HomeUpcomingTransitsCubit>(
          lazy: false,
          create: (_) {
            final cubit = HomeUpcomingTransitsCubit(repository, cache);
            controllers.add(cubit);
            unawaited(
              cubit.load(
                ownerUserId: 'test-user',
                mode: AstrologyMode.western,
                languageCode: 'en',
                contextKey: 'generation-${harness.manager.contentRevision}',
              ),
            );
            return cubit;
          },
          child: const SizedBox(key: HomeKey.screen),
        ),
      );
      await tester.pumpWidget(harness.app);
      await tester.pumpAndSettle();
      expect(repository.calls, 1);
      harness.authBloc.acknowledge(AppLanguageChoice.en);
      await tester.pumpAndSettle();
      expect(controllers.first.isClosed, isTrue);
      expect(repository.calls, 2);
      expect(cache.value, 'generation-1');
      repository.old.complete([]);
      await tester.pumpAndSettle();
      expect(cache.value, 'generation-1');
      expect(cache.events, ['clear', 'new-write']);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'onboarding Aha navigation during a content refresh is not replaced by Home',
    (tester) async {
      final cache = _AcknowledgementCache();
      addTearDown(() {
        if (!cache.releaseOld.isCompleted) cache.releaseOld.complete();
      });
      final harness = await _RestartHarness.create(
        upcomingCache: cache,
        homeBuilder: (_) {
          unawaited(
            cache.write(
              ownerUserId: 'test-user',
              mode: AstrologyMode.western,
              languageCode: 'en',
              transits: [],
              fetchedAt: DateTime.now(),
              contextKey: 'old-server-language',
            ),
          );
          return const SizedBox(key: HomeKey.screen);
        },
      );
      await tester.pumpWidget(harness.app);
      await tester.pumpAndSettle();
      harness.authBloc.acknowledge(AppLanguageChoice.en);
      await tester.pumpAndSettle();
      final onboardingArgs = Object();
      harness.router.push(Routes.ahaMoment, extra: onboardingArgs);
      await tester.pump();
      cache.releaseOld.complete();
      await tester.pumpAndSettle();
      expect(
        harness.router.routerDelegate.currentConfiguration.last.matchedLocation,
        Routes.ahaMoment,
      );
      expect(
        (harness.router.routerDelegate.currentConfiguration.last
                as ImperativeRouteMatch)
            .matches
            .extra,
        onboardingArgs,
        reason: 'Onboarding Continue must retain its paywall contract',
      );
      await tester.pump(const Duration(seconds: 4));
      expect(
        harness.router.routerDelegate.currentConfiguration.last.matchedLocation,
        Routes.ahaMoment,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('same-frame acknowledgement preserves onboarding Aha extras', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    final onboardingArgs = Object();
    harness.authBloc.acknowledge(AppLanguageChoice.en);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      harness.router.push(Routes.ahaMoment, extra: onboardingArgs);
    });
    await tester.pumpAndSettle();
    final top = harness.router.routerDelegate.currentConfiguration.last;
    expect(top, isA<ImperativeRouteMatch>());
    expect((top as ImperativeRouteMatch).matches.extra, same(onboardingArgs));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('acknowledgement does not remount an already pushed Aha route', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    harness.router.push(Routes.ahaMoment);
    await tester.pumpAndSettle();
    final controllerCount = harness.closedControllers.length;
    harness.authBloc.acknowledge(AppLanguageChoice.en);
    await tester.pumpAndSettle();
    expect(
      harness.closedControllers.length,
      controllerCount,
      reason: 'Aha state and viewed analytics must not be recreated',
    );
    expect(
      harness.router.routerDelegate.currentConfiguration.last.matchedLocation,
      Routes.ahaMoment,
    );
    harness.router.pop();
    await tester.pumpAndSettle();
    expect(
      harness.closedControllers.length,
      greaterThan(controllerCount),
      reason: 'The deferred refresh must run once Continue returns to Home',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'acknowledgement preserves a pushed route until Home can refresh',
    (tester) async {
      final harness = await _RestartHarness.create(
        initialLocation: Routes.notifications,
      );
      await tester.pumpWidget(harness.app);
      await tester.pumpAndSettle();
      harness.authBloc.acknowledge(AppLanguageChoice.en);
      await tester.pumpAndSettle();
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        Routes.notifications,
      );
      expect(harness.manager.contentRevision, 1);
      harness.router.go(Routes.home);
      await tester.pumpAndSettle();
      expect(find.byKey(HomeKey.screen), findsOneWidget);
      expect(harness.authBloc.startupCount, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'language refresh preserves the active route instead of going Home',
    (tester) async {
      final harness = await _RestartHarness.create(
        initialLocation: Routes.notifications,
      );
      await tester.pumpWidget(harness.app);
      await tester.pumpAndSettle();
      harness.languageBloc.add(const AppLanguageEvent.languageChanged('vi'));
      await tester.pumpAndSettle();
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        Routes.notifications,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Settings language selection restarts at Home', (tester) async {
    final harness = await _RestartHarness.create(
      initialLocation: Routes.notifications,
    );
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    await tester.pumpAndSettle();
    expect(harness.router.routeInformationProvider.value.uri.path, Routes.home);
    expect(harness.manager.languageCode, 'vi');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'local choice and acknowledgement retain the mounted onboarding draft',
    (tester) async {
      final harness = await _RestartHarness.create();
      harness.authBloc.requireOnboarding();
      harness.router.go(Routes.onboarding);
      await tester.pumpWidget(harness.app);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(HomeKey.transitRetryButton));
      await tester.pump();
      harness.languageBloc.add(const AppLanguageEvent.languageChanged('vi'));
      await tester.pumpAndSettle();
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        Routes.onboarding,
      );
      expect(
        tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
        'draft:1',
      );
      harness.authBloc.acknowledge(AppLanguageChoice.vi);
      await tester.pumpAndSettle();
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        Routes.onboarding,
      );
      expect(
        tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
        'draft:1',
      );
      expect(harness.authBloc.state, isA<AuthOnboardingRequired>());
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('language restart retains saved Synastry seven-year request', (
    tester,
  ) async {
    final repository = _SavedSynastryRepository();
    final workflows = <SynastryWorkflowBloc>[];
    final harness = await _RestartHarness.create(
      homeBuilder: (_) => BlocProvider<SynastryWorkflowBloc>(
        lazy: false,
        create: (_) {
          final bloc = SynastryWorkflowBloc(repository);
          workflows.add(bloc);
          return bloc..add(const SynastryWorkflowEvent.started());
        },
        child: const SizedBox(key: HomeKey.screen),
      ),
    );
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    final original = workflows.single;
    original.add(const SynastryWorkflowEvent.profileOpened('p1'));
    await tester.pumpAndSettle();
    expect(repository.windows, [SynastryWindowPreset.sevenYears]);
    expect(original.state.pendingTurn?.id, repository.turn.id);
    original.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pump();

    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    await tester.pumpAndSettle();

    expect(original.isClosed, isTrue);
    expect(workflows, hasLength(2));
    expect(workflows.last, isNot(same(original)));
    expect(harness.manager.languageCode, 'vi');
    expect(repository.windows, [
      SynastryWindowPreset.sevenYears,
    ], reason: 'changing language must not submit a reading');

    final recreated = workflows.last;
    recreated.add(const SynastryWorkflowEvent.profileOpened('p1'));
    await tester.pumpAndSettle();
    expect(repository.windows, [
      SynastryWindowPreset.sevenYears,
      SynastryWindowPreset.sevenYears,
    ]);
    expect(recreated.state.pendingTurn?.id, repository.turn.id);
    recreated.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pump();
    harness.authBloc.acknowledge(AppLanguageChoice.vi);
    await tester.pumpAndSettle();
    expect(workflows, hasLength(3));
    expect(
      repository.windows,
      [SynastryWindowPreset.sevenYears, SynastryWindowPreset.sevenYears],
      reason: 'account acknowledgement must not generate another paid reading',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'explicit reload recreates Home without changing locale or auth',
    (tester) async {
      final harness = await _RestartHarness.create();
      await tester.pumpWidget(harness.app);
      await tester.pumpAndSettle();
      final navigator = rootNavigatorKey.currentState;
      final user = harness.authBloc.state.user;
      final startupCount = harness.authBloc.startupCount;
      await tester.tap(find.byKey(HomeKey.transitRetryButton));
      await tester.pump();

      AstaraApp.restartUi(tester.element(find.byKey(HomeKey.screen)));
      await tester.pumpAndSettle();

      expect(rootNavigatorKey.currentState, isNot(same(navigator)));
      expect(harness.closedControllers, hasLength(1));
      expect(harness.closedControllers.single.isClosed, isTrue);
      expect(harness.loadedLanguages, ['en', 'en']);
      expect(
        tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
        'en:0',
      );
      expect(harness.authBloc.state.user, same(user));
      expect(harness.authBloc.startupCount, startupCount);
      expect(harness.router.canPop(), isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('waits for restoration then syncs the selected language', (
    tester,
  ) async {
    final manager = AppLanguageManager();
    final languageBloc = AppLanguageBloc(_InMemorySecureStore());
    final authBloc = AuthBloc(
      _UnusedAuthRepository(),
      LocalAuthSessionStore(_InMemorySecureStore()),
      _UnusedUserRepository(),
      _UnusedPaymentRepository(),
    );
    addTearDown(languageBloc.close);
    addTearDown(authBloc.close);

    var startupReady = 0;
    await tester.pumpWidget(
      AstaraApp(
        onStartupReady: () => startupReady++,
        authBloc: authBloc,
        appLanguageBloc: languageBloc,
        appLanguageManager: manager,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );

    expect(find.byKey(AppLanguageKey.materialApp), findsNothing);

    languageBloc.add(const AppLanguageEvent.languageChanged('vi'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(
      find.byKey(AppLanguageKey.materialApp),
    );
    expect(app.locale, const Locale('vi'));
    expect(manager.languageCode, 'vi');
    expect(startupReady, 1);
    await tester.pump();
    expect(startupReady, 1);
  });

  testWidgets(
    'releases the launch screen with measurement consent enabled in the app',
    (tester) async {
      final harness = await _RestartHarness.create();
      final consent = AdsConsentService(harness.store);
      addTearDown(consent.dispose);
      var startupReady = 0;

      await tester.pumpWidget(
        AstaraApp(
          adsConsent: consent,
          onStartupReady: () => startupReady++,
          authBloc: harness.authBloc,
          appLanguageBloc: harness.languageBloc,
          appLanguageManager: harness.manager,
          routerConfig: harness.router,
        ),
      );
      await tester.pumpAndSettle();

      final home = find.byKey(HomeKey.screen);
      expect(home, findsOneWidget);
      expect(tester.element(home).read<AdsConsentService?>(), same(consent));
      expect(startupReady, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final destination in [Routes.home, Routes.login]) {
    testWidgets(
      'retains launch screen through async redirect to $destination',
      (tester) async {
        final restoration = Completer<String?>();
        final harness = await _RestartHarness.create(
          languageRestoration: restoration,
        );
        final redirect = Completer<String?>();
        final router = GoRouter(
          initialLocation: Routes.splash,
          routes: [
            GoRoute(
              path: Routes.splash,
              redirect: (_, _) => redirect.future,
              builder: (_, _) => const SizedBox.shrink(),
            ),
            GoRoute(
              path: destination,
              builder: (_, _) => const Scaffold(key: HomeKey.screen),
            ),
          ],
        );
        addTearDown(router.dispose);
        var startupReady = 0;
        await tester.pumpWidget(
          AstaraApp(
            onStartupReady: () {
              expect(find.byKey(HomeKey.screen), findsOneWidget);
              startupReady++;
            },
            authBloc: harness.authBloc,
            appLanguageBloc: harness.languageBloc,
            appLanguageManager: harness.manager,
            routerConfig: router,
          ),
        );
        expect(startupReady, 0);
        restoration.completeError(StateError('secure store unavailable'));
        await tester.pumpAndSettle();
        expect(startupReady, 0);
        redirect.complete(destination);
        await tester.runAsync(() async {
          await tester.pumpAndSettle();
          await Future.wait([
            precacheImage(
              Assets.images.imageWelcomeBackground.provider(),
              tester.element(find.byKey(HomeKey.screen)),
            ),
            precacheImage(
              Assets.images.imageWelcomeHero.provider(),
              tester.element(find.byKey(HomeKey.screen)),
            ),
          ]);
        });
        await tester.pumpAndSettle();
        expect(startupReady, 1);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final authFirst in [true, false]) {
    testWidgets(
      'replays a pending push once after delayed auth and language (${authFirst ? 'auth' : 'language'} first)',
      (tester) async {
        final restoration = Completer<String?>();
        final harness = await _RestartHarness.create(
          languageRestoration: restoration,
          authenticated: false,
        );
        final push = _PushService();
        final navigation = _NavigationRecorder();
        var startupReady = 0;
        addTearDown(push.close);
        await tester.pumpWidget(
          AstaraApp(
            onStartupReady: () => startupReady++,
            authBloc: harness.authBloc,
            appLanguageBloc: harness.languageBloc,
            appLanguageManager: harness.manager,
            routerConfig: harness.router,
            pushNotificationService: push,
            notificationNavigationService: navigation,
          ),
        );
        const message = PushMessage(
          data: {
            'type': 'dasha-upcoming',
            'notificationId': 'delayed-notice',
            'recipientUserId': 'test-user',
          },
        );
        push.opened.add(message);
        await tester.pumpAndSettle();
        expect(navigation.followedPayloads, isEmpty);
        expect(find.byKey(AppLanguageKey.materialApp), findsNothing);
        expect(startupReady, 0);

        if (authFirst) {
          harness.authBloc.completeAuthentication();
        } else {
          restoration.complete('en');
        }
        await tester.pumpAndSettle();
        expect(navigation.followedPayloads, isEmpty);

        if (authFirst) {
          restoration.complete('en');
        } else {
          harness.authBloc.completeAuthentication();
        }
        await tester.pumpAndSettle();
        expect(find.byKey(AppLanguageKey.materialApp), findsOneWidget);
        expect(navigation.followedPayloads, [message.data]);
        expect(navigation.routerLocations, [Routes.home]);
        expect(startupReady, 1);

        push.opened.add(message);
        await tester.pumpAndSettle();
        expect(navigation.followedPayloads, hasLength(1));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('recreates Home and its shell state in the persisted language', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    final oldNavigator = rootNavigatorKey.currentState;
    final user = harness.authBloc.state.user;
    final startupCount = harness.authBloc.startupCount;

    await tester.tap(find.byKey(HomeKey.transitRetryButton));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
      'en:1',
    );

    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    await tester.pumpAndSettle();

    expect(harness.loadedLanguages, ['en', 'vi']);
    expect(harness.manager.contentRevision, 1);
    expect(harness.closedControllers, hasLength(1));
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
      'vi:0',
    );
    expect(rootNavigatorKey.currentState, isNot(same(oldNavigator)));
    expect(harness.router.routeInformationProvider.value.uri.path, Routes.home);
    expect(harness.authBloc.state.user, same(user));
    expect(harness.authBloc.startupCount, startupCount);
    expect(harness.store.values[AppLanguageBloc.cacheKey], 'vi');
    expect(harness.store.values['retained-data'], 'saved');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('drops a pushed route and returns to a fresh Home', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    harness.router.push(Routes.notifications);
    await tester.pumpAndSettle();
    expect(harness.router.canPop(), isTrue);

    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    await tester.pumpAndSettle();

    expect(harness.router.routeInformationProvider.value.uri.path, Routes.home);
    expect(harness.router.canPop(), isFalse);
    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(harness.loadedLanguages.last, 'vi');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'already restored language syncs requests without losing deep link',
    (tester) async {
      final harness = await _RestartHarness.create(
        initialLocation: Routes.notifications,
        syncManager: false,
      );
      await tester.pumpWidget(harness.app);
      await tester.pumpAndSettle();

      expect(harness.manager.languageCode, 'en');
      expect(harness.manager.contentRevision, 0);
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        Routes.notifications,
      );
      expect(harness.closedControllers, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('same language and failed persistence leave the UI mounted', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    final oldNavigator = rootNavigatorKey.currentState;
    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('en', restartFromSettings: true),
    );
    await tester.pumpAndSettle();
    harness.store.failWrites = true;
    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    await tester.pumpAndSettle();

    expect(rootNavigatorKey.currentState, same(oldNavigator));
    expect(harness.loadedLanguages, ['en']);
    expect(harness.closedControllers, isEmpty);
    expect(harness.languageBloc.state.languageCode, 'en');
    expect(harness.store.values[AppLanguageBloc.cacheKey], 'en');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('coalesces persisted locale changes before the new UI mounts', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    var ready = harness.languageBloc.stream.firstWhere(
      (state) => state.languageCode == 'vi',
    );
    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    await tester.runAsync(() => ready);
    ready = harness.languageBloc.stream.firstWhere(
      (state) => state.languageCode == 'en',
    );
    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('en', restartFromSettings: true),
    );
    await tester.runAsync(() => ready);
    await tester.pumpAndSettle();

    expect(harness.loadedLanguages, ['en', 'en']);
    expect(harness.closedControllers, hasLength(1));
    expect(harness.manager.languageCode, 'en');
    expect(harness.manager.contentRevision, 2);
    expect(harness.store.values[AppLanguageBloc.cacheKey], 'en');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('clears an open loading dialog before recreating the navigator', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    AppLoadingDialog.show();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(AppLoadingDialog.isShowing, isTrue);
    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final staleDialog = AppLoadingDialog.isShowing;
    AppLoadingDialog.dismiss();
    expect(staleDialog, isFalse);
    AppLoadingDialog.show();
    await tester.pump();
    expect(AppLoadingDialog.isShowing, isTrue);
    AppLoadingDialog.dismiss();
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('unmounting during the restart gap does not navigate', (
    tester,
  ) async {
    final harness = await _RestartHarness.create();
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    harness.router.go(Routes.notifications);
    await tester.pumpAndSettle();
    final ready = harness.languageBloc.stream.firstWhere(
      (state) => state.languageCode == 'vi',
    );
    harness.languageBloc.add(
      const AppLanguageEvent.languageChanged('vi', restartFromSettings: true),
    );
    await tester.runAsync(() => ready);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(
      harness.router.routeInformationProvider.value.uri.path,
      Routes.notifications,
    );
    expect(tester.takeException(), isNull);
  });
}

final class _SavedSynastryRepository implements ISynastryRepository {
  final windows = <SynastryWindowPreset>[];
  final turn = SynastryTurn(
    id: 'saved-seven-year-turn',
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.sevenYears,
    status: SynastryTurnStatus.answeredOpened,
    createdAt: DateTime.utc(2026, 9, 23),
  );

  @override
  Future<List<SynastryProfile>> getProfiles() async => [
    SynastryProfile(
      id: 'p1',
      name: 'Saved partner',
      birthDate: '1992-04-18',
      birthTime: '07:30:00',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      gender: SynastryProfileGender.female,
      status: SynastryProfileStatus.active,
      createdAt: DateTime.utc(2026, 9, 23),
    ),
  ];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 1,
    turnGrant: 1,
    profilesUsed: 1,
    profileCap: 1,
    tier: SynastryTier.free,
    canCreateProfile: false,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      SynastryTurnPage(turns: [turn], hasNextPage: false);

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    windows.add(windowPreset);
    return turn;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _RestartHarness {
  _RestartHarness(this.store, this.languageBloc, this.authBloc, this.manager);

  final _PersistentStore store;
  final AppLanguageBloc languageBloc;
  final _ReadyAuthBloc authBloc;
  final AppLanguageManager manager;
  final loadedLanguages = <String>[];
  final closedControllers = <Cubit<int>>[];
  late final GoRouter router;

  AstaraApp get app => AstaraApp(
    authBloc: authBloc,
    appLanguageBloc: languageBloc,
    appLanguageManager: manager,
    routerConfig: router,
  );

  static Future<_RestartHarness> create({
    String initialLocation = Routes.home,
    bool syncManager = true,
    Completer<String?>? languageRestoration,
    bool authenticated = true,
    WidgetBuilder? homeBuilder,
    IUpcomingTransitCache? upcomingCache,
  }) async {
    final store = _PersistentStore(languageRestoration: languageRestoration);
    final languageBloc = AppLanguageBloc(store);
    final authBloc = _ReadyAuthBloc(
      authenticated: authenticated,
      upcomingCache: upcomingCache,
    );
    final harness = _RestartHarness(
      store,
      languageBloc,
      authBloc,
      AppLanguageManager(),
    );
    if (languageRestoration == null) {
      final ready = languageBloc.stream.firstWhere(
        (state) => state is AppLanguageReady,
      );
      languageBloc.add(const AppLanguageEvent.initialRequested());
      await ready;
    }
    if (syncManager) harness.manager.updateLanguage('en');
    harness.router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      routes: [
        ShellRoute(
          builder: (context, state, child) => BlocProvider<_ReloadController>(
            lazy: false,
            create: (_) => _ReloadController(harness.closedControllers),
            child: child,
          ),
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, state) =>
                  homeBuilder?.call(context) ??
                  _ReloadHome(
                    key: HomeKey.screen,
                    onLoad: () {
                      harness.loadedLanguages.add(harness.manager.languageCode);
                      return harness.manager.languageCode;
                    },
                  ),
            ),
            GoRoute(
              path: Routes.onboarding,
              builder: (_, _) =>
                  _ReloadHome(key: HomeKey.screen, onLoad: () => 'draft'),
            ),
            GoRoute(
              path: Routes.ahaMoment,
              builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
            ),
            GoRoute(
              path: Routes.notifications,
              builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
            ),
          ],
        ),
      ],
    );
    addTearDown(harness.router.dispose);
    addTearDown(languageBloc.close);
    addTearDown(authBloc.close);
    return harness;
  }
}

final class _PersistentStore implements SecureStore {
  _PersistentStore({this.languageRestoration});

  final Completer<String?>? languageRestoration;
  final values = <String, String>{
    AppLanguageBloc.cacheKey: 'en',
    'retained-data': 'saved',
  };
  bool failWrites = false;

  @override
  Future<String?> read(String key) async =>
      key == AppLanguageBloc.cacheKey && languageRestoration != null
      ? languageRestoration!.future
      : values[key];

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('storage unavailable');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async => values.remove(key);
}

final class _ReadyAuthBloc extends AuthBloc {
  _ReadyAuthBloc({
    bool authenticated = true,
    IUpcomingTransitCache? upcomingCache,
  }) : super(
         _UnusedAuthRepository(),
         LocalAuthSessionStore(_InMemorySecureStore()),
         _UnusedUserRepository(),
         _UnusedPaymentRepository(),
         upcomingTransitCache: upcomingCache,
       ) {
    if (authenticated) {
      completeAuthentication();
    } else {
      emit(const AuthState.loading());
    }
  }

  void completeAuthentication() {
    emit(
      const AuthState.authenticated(
        UserEntity(
          id: 'test-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
        ),
      ),
    );
  }

  void acknowledge(AppLanguageChoice language) {
    switch (state) {
      case final AuthAuthenticated current:
        emit(
          current.copyWith(
            acknowledgedLanguage: language,
            languageAcknowledgementRevision: 1,
          ),
        );
      case final AuthOnboardingRequired current:
        emit(
          current.copyWith(
            acknowledgedLanguage: language,
            languageAcknowledgementRevision: 1,
          ),
        );
      default:
        break;
    }
  }

  void requireOnboarding() => emit(
    AuthState.onboardingRequired(
      state.user!.copyWith(hasCompletedOnboarding: false),
    ),
  );

  int startupCount = 0;

  @override
  void add(AuthEvent event) {
    if (event is AuthStartupRequested) {
      startupCount++;
      return;
    }
    super.add(event);
  }
}

final class _PushService implements PushNotificationService {
  final opened = StreamController<PushMessage>.broadcast();

  @override
  Stream<PushMessage> get openedMessages => opened.stream;

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  Future<void> close() => opened.close();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _NavigationRecorder implements NotificationNavigationService {
  final followedPayloads = <Map<String, dynamic>>[];
  final routerLocations = <String>[];

  @override
  Future<void> followPushData(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    routerLocations.add(GoRouter.of(context).state.uri.path);
    followedPayloads.add(data);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _ReloadController extends Cubit<int> {
  _ReloadController(this.closedControllers) : super(0);
  final List<Cubit<int>> closedControllers;

  @override
  Future<void> close() {
    closedControllers.add(this);
    return super.close();
  }
}

class _ReloadHome extends StatefulWidget {
  const _ReloadHome({required this.onLoad, super.key});
  final String Function() onLoad;

  @override
  State<_ReloadHome> createState() => _ReloadHomeState();
}

class _ReloadHomeState extends State<_ReloadHome> {
  late final String language = widget.onLoad();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocBuilder<_ReloadController, int>(
      builder: (_, count) =>
          Text('$language:$count', key: HomeKey.transitStatusMessage),
    ),
    floatingActionButton: FloatingActionButton(
      key: HomeKey.transitRetryButton,
      onPressed: () {
        final controller = context.read<_ReloadController>();
        controller.emit(controller.state + 1);
      },
    ),
  );
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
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

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> fetchMe() async => throw ApiException.customError();

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async => throw ApiException.customError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      throw UnimplementedError();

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

final class _AcknowledgementCache implements IUpcomingTransitCache {
  final fence = OwnerWriteFence();
  final releaseOld = Completer<void>();
  final events = <String>[];
  String? value;
  @override
  Future<void> write({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
    required List<TransitEvent> transits,
    required DateTime fetchedAt,
    required String contextKey,
  }) => fence.write(ownerUserId, () async {
    if (contextKey == 'old-server-language') {
      events.add('old-start');
      await releaseOld.future;
      value = contextKey;
      events.add('old-finish');
    } else {
      value = contextKey;
      events.add('new-write');
    }
  });
  @override
  Future<void> clearOwner({required String ownerUserId}) =>
      fence.clear(ownerUserId, () async {
        value = null;
        events.add('clear');
      });
  @override
  Future<UpcomingTransitSnapshot?> read({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  }) async => null;
}

final class _DeferredTransitRepository implements ITransitRepository {
  final old = Completer<List<TransitEvent>>();
  int calls = 0;
  @override
  Future<List<TransitEvent>> loadUpcoming({required String languageCode}) =>
      calls++ == 0 ? old.future : Future.value([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
