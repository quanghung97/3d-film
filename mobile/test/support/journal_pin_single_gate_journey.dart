import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/auth/i_social_auth_service.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/home_page_view.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/journal_pin_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

import 'conversation_repository_test_stubs.dart';
import 'home_dependencies_fixture.dart';
import 'test_auth_bloc.dart';

/// Runs the same real Home/PIN navigation journey on the host and a device.
void registerJournalPinSingleGateJourney({
  Future<void> Function(String state)? capture,
  bool useDeviceViewport = false,
}) {
  testWidgets(
    'journal reentry has one PIN, Back cancels once, and unlock refreshes data',
    (tester) async {
      if (!useDeviceViewport) {
        tester.view
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }
      final now = DateTime.now();
      final selectedDay = DateTime(now.year, now.month);
      final repository = _LeaseJournalRepository()
        ..entries = [_entry('original', selectedDay)];
      final auth = TestAuthBloc(
        user: const UserEntity(
          id: 'test-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          hasJournalPin: true,
          language: 'en',
        ),
      );
      final router = _router(repository, auth);
      final allPins = find.byKey(NavJournalKey.pinScreen, skipOffstage: false);
      try {
        await tester.pumpWidget(_harness(router, repository, auth));
        await _advanceUi(tester);
        await tester.tap(_bottomTab(AppBottomNavDestination.calendar));
        await _advanceUi(tester);
        await tester.tap(find.byKey(CalendarKey.journalTab));
        await _advanceUi(tester);
        expect(allPins, findsOneWidget);
        expect(repository.reads, (0, 0, 0));
        expect(repository.readsWhileLocked, 0);

        await _unlock(tester);
        expect(allPins, findsNothing);
        expect(find.byKey(NavJournalKey.entryCard('original')), findsOneWidget);
        await tester.tap(find.byKey(CalendarKey.day(selectedDay)));
        await _advanceUi(tester);
        expect(repository.reads, (1, 1, 1));
        expect(find.byKey(NavJournalKey.entryCard('original')), findsOneWidget);

        var previousId = 'original';
        DateTime? previousMarker;
        final reentries = [
          (
            name: 'calendar-subtab',
            leave: find.byKey(CalendarKey.personalizedTab),
            returnTo: find.byKey(CalendarKey.journalTab),
          ),
          (
            name: 'bottom-nav',
            leave: _bottomTab(AppBottomNavDestination.home),
            returnTo: _bottomTab(AppBottomNavDestination.calendar),
          ),
        ];
        for (final path in reentries) {
          final before = repository.reads;
          await tester.tap(path.leave);
          await _advanceUi(tester);
          expect(
            repository.readsWhileLocked,
            0,
            reason: '${path.name}: leaving must not read a revoked lease',
          );
          expect(repository.reads, before);
          expect(repository.granted, isFalse);

          final freshId = 'refreshed-${path.name}';
          final markerDay = DateTime(
            now.year,
            now.month,
            path.name == 'bottom-nav' ? 2 : 3,
          );
          repository.entries = [
            _entry(freshId, selectedDay),
            _entry('marker-${path.name}', markerDay),
          ];
          await tester.tap(path.returnTo);
          await _advanceUi(tester);
          expect(allPins, findsOneWidget, reason: path.name);
          expect(repository.reads, before);
          expect(repository.readsWhileLocked, 0);
          await capture?.call('${path.name}-single-pin');

          await tester.tap(find.byKey(NavJournalKey.pinBackButton));
          await _advanceUi(tester);
          expect(allPins, findsNothing, reason: 'one Back closes the only PIN');
          expect(find.byKey(NavJournalKey.lockedPrompt), findsOneWidget);
          expect(repository.reads, before);
          expect(repository.granted, isFalse);
          await capture?.call('${path.name}-cancelled-locked');

          await tester.tap(find.byKey(NavJournalKey.lockedPromptCta));
          await _advanceUi(tester);
          expect(allPins, findsOneWidget);
          expect(repository.reads, before);
          expect(repository.readsWhileLocked, 0);

          await _unlock(tester);
          expect(allPins, findsNothing, reason: 'no hidden PIN after unlock');
          expect(find.byKey(NavJournalKey.entryCard(freshId)), findsOneWidget);
          expect(find.byKey(NavJournalKey.entryCard(previousId)), findsNothing);
          expect(
            find.byKey(CalendarKey.journalMarker(markerDay)),
            findsOneWidget,
          );
          if (previousMarker != null) {
            expect(
              find.byKey(CalendarKey.journalMarker(previousMarker)),
              findsNothing,
            );
          }
          expect(repository.reads, (
            before.$1 + 1,
            before.$2 + 1,
            before.$3 + 1,
          ), reason: 'fresh PIN refreshes list, month and selected day once');
          expect(repository.readsWhileLocked, 0);
          previousId = freshId;
          previousMarker = markerDay;
          await capture?.call('${path.name}-unlocked-refreshed');
        }
      } finally {
        // Stop Home's periodic keepalive in the test body, even on RED.
        await tester.pumpWidget(const SizedBox.shrink());
        await _advanceUi(tester);
        router.dispose();
        auth.close();
        await tester.pump();
      }
    },
  );
}

Finder _bottomTab(AppBottomNavDestination destination) =>
    find.byKey(AppBottomNavKey.tab(destination.name));

// Bounded frames cover the 300ms PIN transition and Home's page animation,
// while allowing BLoC events to run without waiting for periodic animations.
Future<void> _advanceUi(WidgetTester tester) async {
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _unlock(WidgetTester tester) async {
  for (final digit in [1, 2, 3, 4, 5, 6]) {
    await tester.tap(find.byKey(NavJournalKey.pinDigit(digit)));
    await tester.pump();
  }
  await _advanceUi(tester);
}

JournalGateBloc _gate(_LeaseJournalRepository repository, TestAuthBloc auth) =>
    JournalGateBloc(
      repository,
      _UnusedSocialAuthService(),
      auth,
      const NoopAnalyticsService(),
    );

GoRouter _router(_LeaseJournalRepository repository, TestAuthBloc auth) =>
    GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => HomePageView(
            dependencies: homeDependenciesFixture(
              journalRepository: repository,
            ),
          ),
        ),
        GoRoute(
          path: Routes.journalPin,
          builder: (_, state) => BlocProvider<JournalGateBloc>(
            create: (_) => _gate(repository, auth)
              ..add(JournalGateEvent.started(requirePin: state.extra == 'tab')),
            child: const JournalPinScreen(),
          ),
        ),
      ],
    );

Widget _harness(
  GoRouter router,
  _LeaseJournalRepository repository,
  TestAuthBloc auth,
) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp.router(
    routerConfig: router,
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (_, navigator) => MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<AppLanguageBloc>(create: (_) => testAppLanguageBloc()),
        BlocProvider<NotificationBadgeCubit>(
          create: (_) =>
              NotificationBadgeCubit(InertNotificationRepository())..load(),
        ),
        BlocProvider<ConversationListBloc>(
          create: (_) => ConversationListBloc(
            _EmptyConversationRepository(),
            _EmptyConversationCache(),
            'test-user',
          )..add(const ConversationListEvent.started()),
        ),
        BlocProvider<JournalGateBloc>(create: (_) => _gate(repository, auth)),
        BlocProvider<JournalListBloc>(
          create: (_) => JournalListBloc(repository),
        ),
      ],
      child: navigator!,
    ),
  ),
);

JournalEntry _entry(String id, DateTime day) => JournalEntry(
  id: id,
  calendarDayId: day.toYYYYMMDD(),
  title: 'Controlled $id',
  body: 'A journal entry supplied by the test.',
  entryTimestamp: day,
  createdAt: day,
  updatedAt: day,
);

final class _LeaseJournalRepository implements IJournalRepository {
  bool granted = false;
  List<JournalEntry> entries = [];
  int listReads = 0;
  int monthReads = 0;
  int dayReads = 0;
  int readsWhileLocked = 0;

  (int, int, int) get reads => (listReads, monthReads, dayReads);

  void _requireLease() {
    if (granted) return;
    readsWhileLocked++;
    throw const AppFailure(AppFailureReason.journalUnlockRequired);
  }

  @override
  Future<JournalPinStatus> getPinStatus() async =>
      JournalPinStatus(set: true, unlocked: granted);

  @override
  void clearLease() => granted = false;

  @override
  Future<void> lock() async => clearLease();

  @override
  Future<void> unlock({required String pin}) async {
    expectSync(pin, '123456');
    granted = true;
  }

  @override
  Future<DateTime> keepalive() async {
    _requireLease();
    return DateTime.now().add(const Duration(hours: 1));
  }

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    if (day == null) {
      listReads++;
    } else {
      dayReads++;
    }
    _requireLease();
    final matching = entries
        .where(
          (entry) => day == null || entry.entryTimestamp.toYYYYMMDD() == day,
        )
        .toList();
    return JournalEntryPage(
      entries: matching,
      page: page,
      limit: limit,
      total: matching.length,
      totalPages: 1,
      hasNextPage: false,
      hasPrevPage: false,
    );
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async {
    monthReads++;
    _requireLease();
    return [
      for (final day
          in entries.map((entry) => entry.entryTimestamp.toYYYYMMDD()).toSet())
        if (day.startsWith('$month-'))
          JournalCalendarDay(day: day, hasJournal: true),
    ];
  }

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

final class _EmptyConversationCache implements IConversationCache {
  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => const [];

  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
