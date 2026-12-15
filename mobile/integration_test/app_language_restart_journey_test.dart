import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/app.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/presentation/home_page_view.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';

import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/fake_transit_repository.dart';
import '../test/support/upcoming_transit_fixtures.dart';
import '../test/support/home_dependencies_fixture.dart';
import '../test/support/fake_upcoming_transit_cache.dart';
import '../test/app/film_voice_startup_test.dart'
    show registerFilmVoiceStartupTest;
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/i_life_map_chart_repository.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_snapshot.dart';
import 'package:astara/domain/transit/i_upcoming_transit_cache.dart';
import 'package:astara/data/calendar/apis/calendar_api.dart';
import 'package:astara/data/calendar/models/requests/muhurta_request.dart';
import 'package:astara/data/calendar/models/requests/personalized_calendar_request.dart';
import 'package:astara/data/calendar/models/responses/muhurta_response.dart';
import 'package:astara/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:astara/data/calendar/repositories/calendar_repository_impl.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:astara/presentation/nav_chart/keys/chart_key.dart';
import 'package:astara/presentation/app_language/keys/app_language_key.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerFilmVoiceStartupTest();
  testWidgets('App startup reaches its first route with measurement consent', (
    tester,
  ) async {
    final store = _MemoryStore();
    final consent = AdsConsentService(store);
    final languageBloc = AppLanguageBloc(store);
    final authBloc = _JourneyAuthBloc();
    final manager = AppLanguageManager();
    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => const Scaffold(key: HomeKey.screen),
        ),
      ],
    );
    addTearDown(consent.dispose);
    addTearDown(languageBloc.close);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    final ready = languageBloc.stream.firstWhere(
      (state) => state is AppLanguageReady,
    );
    languageBloc.add(const AppLanguageEvent.initialRequested());
    await ready;

    var startupReady = 0;
    await tester.pumpWidget(
      AstaraApp(
        adsConsent: consent,
        onStartupReady: () => startupReady++,
        authBloc: authBloc,
        appLanguageBloc: languageBloc,
        appLanguageManager: manager,
        routerConfig: router,
      ),
    );
    await _pumpJourney(tester);
    final home = find.byKey(HomeKey.screen);
    expect(home, findsOneWidget);
    expect(tester.element(home).read<AdsConsentService?>(), same(consent));
    expect(startupReady, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  registerLanguageRestartJourney();
}

void registerLanguageRestartJourney({
  Future<void> Function(WidgetTester tester, String screen, String language)?
  capture,
}) {
  testWidgets(
    'Profile language change reloads Home while retaining the session',
    (tester) async {
      final store = _MemoryStore();
      final languageBloc = AppLanguageBloc(store);
      final manager = AppLanguageManager();
      final transits = _LocalizedTransitRepository();
      final transitCache = _FreshUpcomingCache();
      final authBloc = _JourneyAuthBloc(upcomingCache: transitCache);
      final calendarApi = _LocalizedCalendarApi();
      final calendarRepository = CalendarRepositoryImpl(calendarApi, manager);
      final chartRepository = _LocalizedChartRepository(manager);
      final journal = InertJournalRepository();
      final conversations = _EmptyConversations();
      final ready = languageBloc.stream.firstWhere(
        (state) => state is AppLanguageReady,
      );
      languageBloc.add(const AppLanguageEvent.initialRequested());
      await ready;
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: Routes.home,
        routes: [
          ShellRoute(
            builder: (context, state, child) => MultiBlocProvider(
              providers: [
                BlocProvider<ConversationListBloc>(
                  lazy: false,
                  create: (_) => ConversationListBloc(
                    conversations,
                    _EmptyCache(),
                    'test-user',
                  )..add(const ConversationListEvent.started()),
                ),
                BlocProvider<NotificationBadgeCubit>(
                  create: (_) =>
                      NotificationBadgeCubit(InertNotificationRepository()),
                ),
                BlocProvider<JournalListBloc>(
                  create: (_) => JournalListBloc(journal),
                ),
              ],
              child: child,
            ),
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => HomePageView(
                  user: authBloc.state.user,
                  dependencies: homeDependenciesFixture(
                    journalRepository: journal,
                    transitRepository: transits,
                    upcomingTransitCache: transitCache,
                    calendarRepository: calendarRepository,
                    lifeMapChartRepository: chartRepository,
                    forceLocalizedRefresh: manager.contentRevision > 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      addTearDown(languageBloc.close);
      addTearDown(authBloc.close);

      var startupReady = 0;
      await tester.pumpWidget(
        RepaintBoundary(
          key: AppLanguageKey.evidenceBoundary,
          child: AstaraApp(
            onStartupReady: () => startupReady++,
            authBloc: authBloc,
            appLanguageBloc: languageBloc,
            appLanguageManager: manager,
            routerConfig: router,
          ),
        ),
      );
      await _pumpJourney(tester);
      final startupEvents = authBloc.dispatchedEvents
          .whereType<AuthStartupRequested>()
          .length;
      final userId = authBloc.state.user!.id;
      expect(transits.upcomingLanguages, ['en']);
      verifyLocalizedHome(tester, 'en');
      expect(startupReady, 1);
      await capture?.call(tester, 'home', 'en');
      await verifyLocalizedTabs(tester, 'en', capture: capture);
      expect(chartRepository.languages, ['en']);
      expect(calendarApi.muhurtaLanguages, ['en']);
      expect(calendarApi.monthLanguages, ['en']);
      final homeBefore = tester
          .widget<PageView>(find.byKey(HomeKey.content))
          .controller!;

      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.profile.name)),
      );
      await _pumpJourney(tester);
      await tester.ensureVisible(
        find.byKey(NavProfileKey.languagePreferenceTile),
      );
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await _pumpJourney(tester);
      expect(
        find.byKey(NavProfileKey.languageSelectionIndicator('en')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(NavProfileKey.languageOption('vi')));
      await _pumpJourney(tester);

      expect(find.byKey(NavProfileKey.languageSheet), findsNothing);
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller,
        isNot(same(homeBefore)),
      );
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        0,
      );
      expect(transits.upcomingLanguages.last, 'vi');
      expect(conversations.loads, greaterThan(1));
      expect(manager.languageCode, 'vi');
      expect(store.values[AppLanguageBloc.cacheKey], 'vi');
      expect(store.values['retained-data'], 'saved');
      expect(authBloc.state.user!.id, userId);
      expect(
        authBloc.dispatchedEvents.whereType<AuthStartupRequested>().length,
        startupEvents,
      );
      expect(router.canPop(), isFalse);
      verifyLocalizedHome(tester, 'vi');
      await capture?.call(tester, 'home', 'vi');
      await verifyLocalizedTabs(tester, 'vi', capture: capture);
      expect(chartRepository.languages, ['en', 'vi']);
      expect(calendarApi.muhurtaLanguages, ['en', 'vi']);
      expect(calendarApi.monthLanguages, ['en', 'vi']);
      if (const bool.fromEnvironment('CAPTURE_LOCALE_UI')) {
        final timestamp = DateTime.now()
            .toUtc()
            .toIso8601String()
            .replaceAll('-', '')
            .replaceAll(':', '')
            .replaceFirst('T', '-')
            .substring(0, 15);
        await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
          'home--after-language-restart--iphone-14-pro-max--vi--western--$timestamp',
        );
      }

      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.profile.name)),
      );
      await _pumpJourney(tester);
      await tester.ensureVisible(
        find.byKey(NavProfileKey.languagePreferenceTile),
      );
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await _pumpJourney(tester);
      expect(
        find.byKey(NavProfileKey.languageSelectionIndicator('vi')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(NavProfileKey.languageOption('en')));
      await _pumpJourney(tester);
      expect(transits.upcomingLanguages, ['en', 'vi', 'en']);
      verifyLocalizedHome(tester, 'en');
      expect(startupReady, 1);
      await capture?.call(tester, 'home', 'en');
      await verifyLocalizedTabs(tester, 'en', capture: capture);
      expect(chartRepository.languages, ['en', 'vi', 'en']);
      expect(calendarApi.muhurtaLanguages, ['en', 'vi', 'en']);
      expect(calendarApi.monthLanguages, ['en', 'vi', 'en']);
      expect(chartRepository.cache.keys, containsAll(['en', 'vi']));
      expect(
        transitCache.delegate.entries.keys.map((key) => key.$3),
        containsAll(['en', 'vi']),
      );
      expect(transitCache.delegate.clearedOwners, isEmpty);
      expect(manager.contentRevision, 2);
      final controllerBeforeAcknowledgement = tester
          .widget<PageView>(find.byKey(HomeKey.content))
          .controller;
      final startupBeforeAcknowledgement = authBloc.dispatchedEvents
          .whereType<AuthStartupRequested>()
          .length;
      authBloc.acknowledgeLanguage(AppLanguageChoice.en);
      await _pumpJourney(tester);
      expect(manager.contentRevision, 3);
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller,
        isNot(same(controllerBeforeAcknowledgement)),
      );
      expect(transits.upcomingLanguages.last, 'en');
      expect(transitCache.delegate.clearedOwners, ['test-user']);
      expect(
        authBloc.dispatchedEvents.whereType<AuthStartupRequested>().length,
        startupBeforeAcknowledgement,
      );
      verifyLocalizedHome(tester, 'en');
      await capture?.call(tester, 'home-account-acknowledged', 'en');
      expect(authBloc.state.user!.id, userId);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}

Future<void> _pumpJourney(WidgetTester tester) async {
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void verifyLocalizedHome(WidgetTester tester, String language) {
  final title = find.byKey(
    HomeKey.transitOrbitSectionTitle('language-transit'),
  );
  expect(title, findsOneWidget);
  expect(tester.widget<Text>(title).data, '$language transit title');
}

Future<void> verifyLocalizedTabs(
  WidgetTester tester,
  String language, {
  Future<void> Function(WidgetTester tester, String screen, String language)?
  capture,
}) async {
  await tester.tap(
    find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
  );
  await _pumpJourney(tester);
  final description = find.byKey(
    CalendarKey.timeWindowDescription('08:00-09:00'),
  );
  await tester.ensureVisible(description);
  await _pumpJourney(tester);
  expect(
    tester.widget<Text>(description).data,
    '$language timing\n+ $language support\n- $language caution',
  );
  await capture?.call(tester, 'calendar', language);

  await tester.tap(
    find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.chart.name)),
  );
  await _pumpJourney(tester);
  await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
  await _pumpJourney(tester);
  final meaning = find.byKey(ChartKey.cycleMeaningText);
  await tester.ensureVisible(meaning);
  await _pumpJourney(tester);
  expect(tester.widget<Text>(meaning).data, '$language cycle meaning');
  await capture?.call(tester, 'cycles', language);
}

final class _LocalizedTransitRepository extends FakeTransitRepository {
  @override
  Future<List<TransitEvent>> loadUpcoming({
    required String languageCode,
  }) async {
    await super.loadUpcoming(languageCode: languageCode);
    return [
      UpcomingTransitFixtures.transits.first.copyWith(
        id: 'language-transit',
        occursAt: DateTime.now().add(const Duration(days: 1)),
        title: '$languageCode transit title',
        description: '$languageCode transit description',
      ),
    ];
  }
}

final class _FreshUpcomingCache implements IUpcomingTransitCache {
  final delegate = FakeUpcomingTransitCache();

  @override
  Future<UpcomingTransitSnapshot?> read({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
  }) => delegate.read(
    ownerUserId: ownerUserId,
    mode: mode,
    languageCode: languageCode,
  );

  @override
  Future<void> write({
    required String ownerUserId,
    required AstrologyMode mode,
    required String languageCode,
    required List<TransitEvent> transits,
    required DateTime fetchedAt,
    required String contextKey,
  }) => delegate.write(
    ownerUserId: ownerUserId,
    mode: mode,
    languageCode: languageCode,
    transits: transits,
    fetchedAt: fetchedAt,
    contextKey: contextKey,
  );

  @override
  Future<void> clearOwner({required String ownerUserId}) =>
      delegate.clearOwner(ownerUserId: ownerUserId);
}

final class _LocalizedCalendarApi implements CalendarApi {
  final muhurtaLanguages = <String>[];
  final monthLanguages = <String>[];

  @override
  Future<ApiResponse<MuhurtaResponse>> getMuhurta(
    MuhurtaRequest request,
  ) async {
    muhurtaLanguages.add(request.language);
    return ApiResponse(
      success: true,
      message: 'OK',
      data: MuhurtaResponse.fromJson({
        'available': true,
        'windows': [
          {
            'startTime': '08:00',
            'endTime': '09:00',
            'quality': 'Suitable',
            'infoTags': ['${request.language} timing'],
            'supportiveReasons': ['${request.language} support'],
            'cautionReasons': ['${request.language} caution'],
          },
        ],
      }),
    );
  }

  @override
  Future<ApiResponse<PersonalizedCalendarResponse>> getPersonalizedCalendar(
    PersonalizedCalendarRequest request,
  ) async {
    monthLanguages.add(request.language);
    return ApiResponse(
      success: true,
      message: 'OK',
      data: PersonalizedCalendarResponse.fromJson({'days': <Object>[]}),
    );
  }
}

final class _LocalizedChartRepository implements ILifeMapChartRepository {
  _LocalizedChartRepository(this.manager);

  final AppLanguageManager manager;
  final languages = <String>[];
  final cache = <String, PartnerChartResult>{};

  @override
  Future<({PartnerChartResult? chart})?> readCachedChart() async {
    final chart = cache[manager.languageCode];
    return chart == null ? null : (chart: chart);
  }

  @override
  Future<PartnerChartResult?> loadChart({String? languageCode}) async {
    final language = manager.languageCode;
    languages.add(language);
    final chart = WesternPartnerChartResult(
      lifePeriods: [
        ChartLifePeriod(
          planet: AstrologyPlanet.sun,
          start: DateTime.utc(2020),
          end: DateTime.utc(2040),
          meaning: {language: '$language cycle meaning'},
        ),
      ],
    );
    cache[language] = chart;
    return chart;
  }

  @override
  Future<List<ChartLifePeriod>?> readCachedMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => null;

  @override
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => [];
}

final class _JourneyAuthBloc extends AuthBloc {
  _JourneyAuthBloc({IUpcomingTransitCache? upcomingCache})
    : super(
        _AuthRepository(),
        LocalAuthSessionStore(_MemoryStore()),
        InertUserRepository(),
        _PaymentRepository(),
        upcomingTransitCache: upcomingCache,
      ) {
    emit(
      const AuthState.authenticated(
        UserEntity(
          id: 'test-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
          accessMode: AccessMode.lifeMap,
          birthHour: 10,
          birthMinute: 30,
          timezone: 'Asia/Ho_Chi_Minh',
          birthTimezone: 'Asia/Ho_Chi_Minh',
          birthLatitude: 21.0285,
          birthLongitude: 105.8542,
        ),
      ),
    );
  }

  void acknowledgeLanguage(AppLanguageChoice language) {
    final current = state as AuthAuthenticated;
    emit(
      current.copyWith(
        user: current.user.copyWith(language: language.code),
        acknowledgedLanguage: language,
        languageAcknowledgementRevision: 1,
      ),
    );
  }

  final dispatchedEvents = <AuthEvent>[];

  @override
  void add(AuthEvent event) {
    if (event is AuthStartupRequested) {
      dispatchedEvents.add(event);
      return;
    }
    dispatchedEvents.add(event);
    super.add(event);
  }
}

final class _AuthRepository implements IAuthRepository {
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

final class _PaymentRepository implements IPaymentRepository {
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

final class _MemoryStore implements SecureStore {
  final values = <String, String>{
    AppLanguageBloc.cacheKey: 'en',
    'retained-data': 'saved',
  };
  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final class _EmptyConversations
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  int loads = 0;
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    loads++;
    return const ConversationPage(
      conversations: [],
      endCursor: null,
      hasNextPage: false,
    );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _EmptyCache implements IConversationCache {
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
  }) async => [];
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
