import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/calendar/entities/muhurta_purpose.dart';
import 'package:astara/domain/journal/entities/journal_calendar_day.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/journal/entities/journal_entry_page.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:astara/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';

import '../test/support/conversation_location_test_doubles.dart';
import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/fake_calendar_repository.dart';
import '../test/support/fake_rectification_repository.dart';
import '../test/support/fake_transit_repository.dart';
import '../test/support/fake_upcoming_transit_cache.dart';
import '../test/support/home_dependencies_fixture.dart';
import '../test/support/notification_repository_test_stubs.dart';
import '../test/core/analytics/fake_analytics_service.dart';

/// End-to-end Flow G journey, driven through the real `buildAppRouter`/DI
/// graph against the same [_JourneyJournalRepository] instance every
/// journal-owning BLoC resolves via `sl` — mirrors
/// `rectification_journey_test.dart`. Covers PR7's own wiring (Q-8 push/pop
/// through `Routes.journalPin`, the tab re-check in
/// `HomePageView._onPageChanged`) around the set-PIN, write, list, detail,
/// and delete screens PR4-PR6 already built and unit-tested individually.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late _JourneyJournalRepository repository;
  late _JourneyAuthBloc authBloc;
  late FakeCalendarRepository calendarRepository;

  setUp(() async {
    repository = _JourneyJournalRepository();
    await sl.reset();
    sl.registerSingleton<IJournalRepository>(repository);
    sl.registerFactory<JournalGateBloc>(
      () => JournalGateBloc(
        repository,
        _UnusedSocialAuthService(),
        authBloc,
        FakeAnalyticsService(),
      ),
    );
    sl.registerFactory<JournalListBloc>(() => JournalListBloc(repository));
    sl.registerFactory<JournalComposeBloc>(
      () => JournalComposeBloc(repository, FakeAnalyticsService()),
    );
    // `_homeRoute` mounts every tab eagerly reachable via the bottom nav, so
    // Home/Ask need real-enough fakes too, exactly as
    // `rectification_journey_test.dart` registers them for its pass-through.
    sl.registerFactoryParam<ConversationListBloc, String, void>(
      (ownerUserId, _) => ConversationListBloc(
        _EmptyConversationRepository(),
        _EmptyConversationListCache(),
        ownerUserId,
      ),
    );
    sl.registerFactory<NotificationBadgeCubit>(
      () => NotificationBadgeCubit(_EmptyNotificationRepository()),
    );
    sl.registerFactory<NotificationStatusCubit>(
      () => NotificationStatusCubit(
        GrantedNotificationPermissionManager(),
        _EmptyNotificationRepository(),
      ),
    );
    // The Home tab (index 0) mounts on the way to the journal tab, so it
    // needs its own cubits — this journey never interacts with Home itself.
    sl.registerFactory<HomeTransitBloc>(
      () => HomeTransitBloc(FakeTransitRepository()),
    );
    sl.registerFactory<HomeUpcomingTransitsCubit>(
      () => HomeUpcomingTransitsCubit(
        FakeTransitRepository(),
        FakeUpcomingTransitCache(),
      ),
    );
    calendarRepository = FakeCalendarRepository();
    sl.registerFactory<CalendarMuhurtaCubit>(
      () => CalendarMuhurtaCubit(
        calendarRepository,
        FakeLocationManager(testCoordinate()),
      ),
    );
    sl.registerFactoryParam<
      InterpretationDeepDiveBloc,
      InterpretationDomain,
      void
    >(
      (domain, _) => InterpretationDeepDiveBloc(
        InertInterpretationRepository(),
        domain,
        FakeAnalyticsService(),
      ),
    );
    sl.registerFactory<SynastryWorkflowBloc>(
      () => SynastryWorkflowBloc(InertSynastryRepository()),
    );
    sl.registerFactory<AddressSearchBloc>(
      () => AddressSearchBloc(InertBirthPlaceRepository()),
    );
    sl.registerFactory<UserProfileBloc>(
      () => UserProfileBloc(_JourneyUserRepository()),
    );
    sl.registerFactory<InterpretationPreferencesBloc>(
      () => InterpretationPreferencesBloc(
        InertPreferencesRepository(),
        FakeAnalyticsService(),
      ),
    );
    sl.registerFactory<RectificationEntryCubit>(
      () => RectificationEntryCubit(FakeRectificationRepository()),
    );
  });

  tearDown(sl.reset);

  testWidgets('all 12 SDK calendar purposes show and reuse their own hours', (
    tester,
  ) async {
    authBloc = _JourneyAuthBloc();
    final router = buildAppRouter(authBloc);
    addTearDown(authBloc.close);
    addTearDown(router.dispose);
    router.go(Routes.home);
    await tester.pumpWidget(_routerHarness(authBloc, router));
    await _settle(tester);
    await tester.tap(
      find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
    );
    await _settle(tester);
    if (const bool.fromEnvironment('CAPTURE_CALENDAR_UI')) {
      const locale = String.fromEnvironment(
        'CALENDAR_LOCALE',
        defaultValue: 'en',
      );
      const stamp = String.fromEnvironment('UI_EVIDENCE_STAMP');
      await binding.takeScreenshot(
        'calendar--initial-contract-selected--iphone-14-pro-max--$locale'
        '--western--$stamp',
      );
    }

    // --- All SDK purposes are reachable and show their own hours;
    // coming back to Contract uses the day's cached answer --------------
    final contractId = 'contract-${_today().toYYYYMMDD()}';
    expect(find.byKey(CalendarKey.timeWindow(contractId)), findsOneWidget);
    expect(MuhurtaPurpose.values, hasLength(12));
    for (final purpose in MuhurtaPurpose.values) {
      final chip = find.byKey(CalendarKey.purposeChip(purpose.name));
      await tester.dragUntilVisible(
        chip,
        find.byKey(CalendarKey.purposeChips),
        const Offset(-120, 0),
      );
      await tester.tap(chip);
      await _settle(tester);
      expect(
        find.byKey(
          CalendarKey.timeWindow('${purpose.name}-${_today().toYYYYMMDD()}'),
        ),
        findsOneWidget,
      );
      if (const bool.fromEnvironment('CAPTURE_CALENDAR_UI') &&
          {
            MuhurtaPurpose.contract,
            MuhurtaPurpose.grandOpening,
            MuhurtaPurpose.medicalTreatment,
            MuhurtaPurpose.other,
          }.contains(purpose)) {
        const locale = String.fromEnvironment(
          'CALENDAR_LOCALE',
          defaultValue: 'en',
        );
        const stamp = String.fromEnvironment('UI_EVIDENCE_STAMP');
        await binding.takeScreenshot(
          'calendar--${purpose.name}-selected--iphone-14-pro-max--$locale'
          '--western--$stamp',
        );
      }
    }
    final contract = find.byKey(
      CalendarKey.purposeChip(MuhurtaPurpose.contract.name),
    );
    await tester.dragUntilVisible(
      contract,
      find.byKey(CalendarKey.purposeChips),
      const Offset(120, 0),
    );
    await tester.tap(contract);
    await _settle(tester);
    expect(find.byKey(CalendarKey.timeWindow(contractId)), findsOneWidget);
    expect(
      calendarRepository.calls.map((call) => call.purpose),
      MuhurtaPurpose.values,
    );
  });

  testWidgets(
    'set-PIN, write an entry, see it in the list, open it, then delete it',
    (tester) async {
      authBloc = _JourneyAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);
      router.go(Routes.home);

      await tester.pumpWidget(_routerHarness(authBloc, router));
      await _settle(tester);

      // --- the Calendar opens unlocked; its Journal sub-tab is gated -------
      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
      );
      await _settle(tester);
      expect(find.byKey(NavJournalKey.pinScreen), findsNothing);

      // --- Personalized Calendar: today's Contract hours, then Business;
      // coming back to Contract shows it without reading it again ---------
      final contractId = 'contract-${_today().toYYYYMMDD()}';
      expect(find.byKey(CalendarKey.timeWindow(contractId)), findsOneWidget);
      await tester.tap(
        find.byKey(CalendarKey.purposeChip(MuhurtaPurpose.business.name)),
      );
      await _settle(tester);
      expect(
        find.byKey(CalendarKey.timeWindow('business-${_today().toYYYYMMDD()}')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(CalendarKey.purposeChip(MuhurtaPurpose.contract.name)),
      );
      await _settle(tester);
      expect(find.byKey(CalendarKey.timeWindow(contractId)), findsOneWidget);
      expect(calendarRepository.calls.map((call) => call.purpose), [
        MuhurtaPurpose.contract,
        MuhurtaPurpose.business,
      ]);

      await tester.tap(find.byKey(CalendarKey.journalTab));
      await _settle(tester);
      expect(find.byKey(NavJournalKey.pinScreen), findsOneWidget);
      expect(repository.getPinStatusCalls, 0);

      // --- G-01/G-02: set a 6-digit PIN, confirm it -----------------------
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
        await tester.pump();
      }
      await _settle(tester);
      for (final digit in [1, 2, 3, 4, 5, 6]) {
        await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
        await tester.pump();
      }
      await _settle(tester);

      // --- G-03 success modal → view journal pops back into the tab ------
      expect(find.byKey(NavJournalKey.successModal), findsOneWidget);
      await tester.tap(find.byKey(NavJournalKey.successCta));
      await _settle(tester);
      expect(find.byKey(NavJournalKey.pinScreen), findsNothing);
      expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
      expect(find.byKey(NavJournalKey.emptyState), findsOneWidget);

      // --- G-14 write: the empty state's CTA opens the compose screen ----
      await tester.tap(find.byKey(NavJournalKey.emptyCta));
      await _settle(tester);
      expect(find.byKey(NavJournalKey.composeScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(NavJournalKey.composeBodyField),
        'Wrote through the whole Flow G journey today.',
      );
      await tester.pump();
      await tester.tap(find.byKey(NavJournalKey.composeSaveButton));
      await _settle(tester);
      expect(find.byKey(NavJournalKey.composeScreen), findsNothing);
      expect(repository.entries, hasLength(1));
      expect(repository.entries.single.title, isNull);
      expect(
        repository.entries.single.body,
        'Wrote through the whole Flow G journey today.',
      );
      final entryId = repository.entries.single.id;

      // --- 7.3: the Chronicle List has no pull-to-refresh in its empty
      // state (JournalListEmptyState renders no scrollable), so returning to
      // the tab is how a real user would see their new entry — leaving and
      // coming back exercises `HomePageView`'s re-check branch, which
      // rebuilds the shell's `JournalListBloc` and re-fetches. ------------
      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.home.name)),
      );
      await _settle(tester);
      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
      );
      await _settle(tester);
      expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
      expect(find.byKey(NavJournalKey.entryCard(entryId)), findsOneWidget);

      // --- G-17 detail --------------------------------------------------
      await tester.tap(find.byKey(NavJournalKey.entryCard(entryId)));
      await _settle(tester);
      expect(find.byKey(NavJournalKey.detailScreen), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(NavJournalKey.detailBody)).data,
        'Wrote through the whole Flow G journey today.',
      );

      // --- G-20 delete confirm -> deletes and pops back to the list ------
      await tester.tap(find.byKey(NavJournalKey.detailMoreButton));
      await _settle(tester);
      expect(find.byKey(NavJournalKey.deleteConfirmModal), findsOneWidget);
      await tester.tap(find.byKey(NavJournalKey.deleteConfirmCta));
      await _settle(tester);
      expect(find.byKey(NavJournalKey.detailScreen), findsNothing);
      expect(repository.entries, isEmpty);

      // --- re-check again (same reasoning as above) to see the empty list
      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.home.name)),
      );
      await _settle(tester);
      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.calendar.name)),
      );
      await _settle(tester);
      expect(find.byKey(NavJournalKey.emptyState), findsOneWidget);
      expect(find.byKey(NavJournalKey.entryCard(entryId)), findsNothing);
    },
    skip: const bool.fromEnvironment('CAPTURE_CALENDAR_UI'),
  );
}

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

Future<void> _settle(WidgetTester tester) => tester.pumpAndSettle(
  const Duration(milliseconds: 100),
  EnginePhase.sendSemanticsUpdate,
  const Duration(seconds: 20),
);

Widget _routerHarness(AuthBloc authBloc, GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => BlocProvider<AuthBloc>.value(
    value: authBloc,
    child: MaterialApp.router(
      theme: AppTheme.western,
      locale: const Locale(
        String.fromEnvironment('CALENDAR_LOCALE', defaultValue: 'en'),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ),
);

const _user = UserEntity(
  id: 'journal-journey-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  timezone: 'Asia/Ho_Chi_Minh',
  hasJournalPin: false,
);

/// Authenticated from construction, mirroring
/// `rectification_journey_test.dart`'s `_JourneyAuthBloc`.
final class _JourneyAuthBloc extends AuthBloc {
  _JourneyAuthBloc()
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_NoopSecureStore()),
        _JourneyUserRepository(),
        _UnusedPaymentRepository(),
      ) {
    emit(const AuthState.authenticated(_user));
  }
}

/// In-memory fake standing in for the whole journal API surface this
/// journey drives: `setPin`/`getEntries` back [JournalGateBloc]'s probe,
/// `createEntry`/`deleteEntry` back the compose/detail screens' actions —
/// all against the one list `JournalListBloc` also reads.
final class _JourneyJournalRepository implements IJournalRepository {
  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async => DateTime.now().toUtc();

  @override
  Future<void> lock() async {}

  bool _pinSet = false;
  int getPinStatusCalls = 0;
  final List<JournalEntry> entries = [];
  var _nextId = 0;

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    if (!_pinSet) {
      throw ApiException.fromResponse(
        const ApiResponse<dynamic>(
          success: false,
          message: '',
          error: ApiError(
            code: 'VAL-001',
            meta: {'reason': 'journal_pin_required'},
          ),
        ),
      );
    }
    return JournalEntryPage(
      entries: List.unmodifiable(entries),
      page: 1,
      limit: limit,
      total: entries.length,
      totalPages: 1,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async => [];

  @override
  Future<void> setPin({required String pin, required String confirmPin}) async {
    // A real backend unlocks the session as part of setting the PIN; this
    // journey never exercises a separate `unlock` call.
    _pinSet = true;
  }

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) => throw UnimplementedError();

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) => throw UnimplementedError();

  @override
  Future<JournalEntry> createEntry({
    required String body,
    String? title,
  }) async {
    final now = DateTime(2026, 9, 21, 8);
    final entry = JournalEntry(
      id: 'entry-${_nextId++}',
      calendarDayId: 'day-1',
      body: body,
      title: title,
      entryTimestamp: now,
      createdAt: now,
      updatedAt: now,
    );
    entries.insert(0, entry);
    return entry;
  }

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteEntry(String id) async {
    entries.removeWhere((e) => e.id == id);
  }

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();

  @override
  Future<JournalPinStatus> getPinStatus() async {
    getPinStatusCalls++;
    return const JournalPinStatus(set: true, unlocked: true);
  }

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) {
    throw UnimplementedError();
  }
}

final class _JourneyUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> fetchMe() async => _user.copyWith(hasJournalPin: true);

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _NoopSecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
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

  @override
  Future<void> logout() => throw UnimplementedError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}

final class _UnusedSocialAuthService implements ISocialAuthService {
  @override
  Future<SocialSignInResult> signIn(SocialAuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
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
