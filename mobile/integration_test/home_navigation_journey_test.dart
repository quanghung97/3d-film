import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/home_screen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/home_page_view.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/rectification/intro/rectification_intro_screen.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';

import '../test/presentation/home/home_life_map_domain_content_test.dart'
    as life_map;
import '../test/support/test_auth_bloc.dart';
import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/fake_rectification_repository.dart';
import '../test/support/fake_transit_repository.dart';
import '../test/support/notification_repository_test_stubs.dart';
import '../test/core/analytics/fake_analytics_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  life_map.main();

  testWidgets('selects each Home tab through the PageView', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    for (final destination in AppBottomNavDestination.values) {
      expect(find.byKey(AppBottomNavKey.tab(destination.name)), findsOneWidget);
      await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
      await tester.pumpAndSettle();
      if (destination == AppBottomNavDestination.journal &&
          find.byKey(NavJournalKey.pinBackButton).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(NavJournalKey.pinBackButton));
        await tester.pumpAndSettle();
      }
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        closeTo(destination.index, 0.01),
      );
      if (destination == AppBottomNavDestination.profile) {
        expect(find.byKey(NavProfileKey.notificationOption), findsOneWidget);
        expect(find.byKey(NavProfileKey.notificationSwitch), findsOneWidget);
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('jumps directly to a distant Home tab', (tester) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    const destination = AppBottomNavDestination.profile;
    await tester.tap(find.byKey(AppBottomNavKey.tab(destination.name)));
    await tester.pump();

    expect(
      tester
          .widget<Opacity>(
            find.byKey(AppBottomNavKey.tabOpacity(destination.name)),
          )
          .opacity,
      1.0,
    );
    for (final other in AppBottomNavDestination.values) {
      if (other == destination) continue;
      expect(
        tester
            .widget<Opacity>(find.byKey(AppBottomNavKey.tabOpacity(other.name)))
            .opacity,
        0.3,
      );
    }
    expect(
      tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
      closeTo(destination.index, 0.01),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the language selector from Profile settings', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.profile.name)),
    );
    await tester.pumpAndSettle();

    final languagePreference = find.byKey(NavProfileKey.languagePreferenceTile);
    await tester.ensureVisible(languagePreference);
    await tester.tap(languagePreference);
    await tester.pumpAndSettle();

    expect(find.byKey(NavProfileKey.languageSheet), findsOneWidget);
    expect(
      find.byKey(
        NavProfileKey.languageSelectionIndicator(
          AppLanguageManager.defaultLanguageCode,
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reaches the rectification flow from the Home CTA', (
    tester,
  ) async {
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => BlocProvider<HomeTransitBloc>(
            create: (_) =>
                sl<HomeTransitBloc>()
                  ..add(const HomeTransitEvent.started(AstrologyMode.western)),
            child: Scaffold(body: _testHomeScreen()),
          ),
        ),
        GoRoute(
          path: Routes.rectification,
          builder: (context, state) => const RectificationIntroScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_routedHarness(router));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    final cta = find.byKey(HomeKey.rectificationCta);
    await tester.ensureVisible(cta);
    await tester.tap(cta);
    await tester.pumpAndSettle();

    expect(find.byKey(RectificationKey.introScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _routedHarness(GoRouter router) {
  _ensureHomeRegistrations();
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp.router(
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => BlocProvider<AuthBloc>(
        create: (_) => TestAuthBloc(),
        child: BlocProvider<NotificationBadgeCubit>(
          create: (_) => NotificationBadgeCubit(_EmptyNotificationRepository()),
          child: BlocProvider<HomeTransitBloc>(
            create: (_) => sl<HomeTransitBloc>(),
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    ),
  );
}

Widget _harness() {
  _ensureNotificationStatusRegistration();
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      navigatorKey: rootNavigatorKey,
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<ConversationListBloc>(
        create: (_) => ConversationListBloc(
          _EmptyConversationRepository(),
          _EmptyConversationListCache(),
          'test-user',
        )..add(const ConversationListEvent.started()),
        child: BlocProvider<AuthBloc>(
          create: (_) => TestAuthBloc(),
          // The profile tab listens to the language bloc, so every tab the
          // page view can reach needs it in scope.
          child: BlocProvider<AppLanguageBloc>(
            create: (_) =>
                testAppLanguageBloc()
                  ..add(const AppLanguageEvent.initialRequested()),
            child: BlocProvider<NotificationBadgeCubit>(
              create: (_) =>
                  NotificationBadgeCubit(_EmptyNotificationRepository()),
              child: BlocProvider<JournalGateBloc>(
                create: (_) => JournalGateBloc(
                  _EmptyJournalRepository(),
                  _UnusedSocialAuthService(),
                  TestAuthBloc(),
                  FakeAnalyticsService(),
                ),
                child: BlocProvider<JournalListBloc>(
                  create: (_) => JournalListBloc(_EmptyJournalRepository()),
                  child: const HomePageView(),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void _ensureNotificationStatusRegistration() {
  _ensureHomeRegistrations();
  if (!sl.isRegistered<NotificationStatusCubit>()) {
    sl.registerFactory<NotificationStatusCubit>(
      () => NotificationStatusCubit(
        _FakeNotificationPermissionManager(),
        _EmptyNotificationRepository(),
      ),
    );
  }
}

void _ensureHomeRegistrations() {
  if (!sl.isRegistered<HomeTransitBloc>()) {
    sl.registerFactory<HomeTransitBloc>(
      () => HomeTransitBloc(FakeTransitRepository()),
    );
  }
  if (!sl.isRegistered<InterpretationDeepDiveBloc>()) {
    sl.registerFactoryParam<
      InterpretationDeepDiveBloc,
      InterpretationDomain,
      void
    >(
      (domain, _) => InterpretationDeepDiveBloc(
        _EmptyInterpretationRepository(),
        domain,
        const NoopAnalyticsService(),
      ),
    );
  }
  if (!sl.isRegistered<RectificationEntryCubit>()) {
    sl.registerFactory<RectificationEntryCubit>(
      () => RectificationEntryCubit(FakeRectificationRepository()),
    );
  }
  if (!sl.isRegistered<UserProfileBloc>()) {
    sl.registerFactory<UserProfileBloc>(
      () => UserProfileBloc(_EmptyUserRepository()),
    );
  }
  if (!sl.isRegistered<SynastryWorkflowBloc>()) {
    sl.registerFactory<SynastryWorkflowBloc>(
      () => SynastryWorkflowBloc(_EmptySynastryRepository()),
    );
  }
  if (!sl.isRegistered<AddressSearchBloc>()) {
    sl.registerFactory<AddressSearchBloc>(
      () => AddressSearchBloc(_EmptyBirthPlaceRepository()),
    );
  }
  if (!sl.isRegistered<IJournalRepository>()) {
    sl.registerLazySingleton<IJournalRepository>(_EmptyJournalRepository.new);
  }
}

Widget _testHomeScreen() {
  final repository = _EmptyInterpretationRepository();
  final blocs = {
    for (final domain in InterpretationDomain.values)
      domain: InterpretationDeepDiveBloc(
        repository,
        domain,
        const NoopAnalyticsService(),
      ),
  };

  return HomeScreen(
    deepDiveBlocs: blocs,
    currentDomainNotifider: ValueNotifier(InterpretationDomain.summary),
  );
}

final class _EmptyConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => const ConversationPage(
    conversations: [],
    endCursor: null,
    hasNextPage: false,
  );

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _EmptyConversationListCache implements IConversationCache {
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

final class _EmptyNotificationRepository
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

final class _FakeNotificationPermissionManager
    implements INotificationPermissionManager {
  @override
  Future<NotificationPermissionState> getNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  Future<void> openNotificationSettings() async {}
}

final class _EmptyInterpretationRepository
    implements IInterpretationRepository {
  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => throw UnimplementedError();

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => const Stream<InterpretationStreamEvent>.empty();
}

final class _EmptyUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() async => const UserEntity(
    id: 'test-user',
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'en',
  );

  @override
  Future<void> deleteAccount() async {}
}

final class _EmptyBirthPlaceRepository implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => [];
}

final class _EmptySynastryRepository implements ISynastryRepository {
  @override
  Future<List<SynastryProfile>> getProfiles() async => [];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 0,
    turnGrant: 0,
    profilesUsed: 0,
    profileCap: 0,
    tier: SynastryTier.free,
    canCreateProfile: false,
    contentLocked: true,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _EmptyJournalRepository implements IJournalRepository {
  @override
  void clearLease() {}

  @override
  Future<void> lock() async {}

  @override
  Future<JournalPinStatus> getPinStatus() async =>
      const JournalPinStatus(set: true, unlocked: true);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
}
