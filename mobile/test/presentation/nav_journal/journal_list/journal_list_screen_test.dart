import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/common/widgets/app_calendar_month/app_calendar_month.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/entities/journal_pin_status.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/journal_list_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

JournalEntry _entry(String id, {String? title}) => JournalEntry(
  id: id,
  calendarDayId: 'day-$id',
  body: 'Body preview for $id.',
  title: title,
  entryTimestamp: DateTime(2026, 9, 19, 6, 45),
  createdAt: DateTime(2026, 9, 19, 6, 45),
  updatedAt: DateTime(2026, 9, 19, 6, 45),
);

/// The 15-minute idle re-lock (`journal.service.ts` `assertUnlocked()`).
final _relockError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: '',
    error: ApiError(code: 'AUTH-013'),
  ),
);

/// An ordinary failure — must render a recoverable error, not the PIN route.
final _serverError = ApiException.fromResponse(
  const ApiResponse<dynamic>(
    success: false,
    message: 'boom',
    error: ApiError(code: 'SRV-001'),
  ),
);

Widget _harness(JournalListBloc bloc) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider.value(
      value: bloc,
      child: const Scaffold(body: JournalListScreen()),
    ),
  ),
);

Widget _routerHarness(JournalListBloc bloc, GoRouter router) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );

GoRouter _listRouter(JournalListBloc bloc) => GoRouter(
  initialLocation: Routes.home,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => BlocProvider.value(
        value: bloc,
        child: const Scaffold(body: JournalListScreen()),
      ),
    ),
    GoRoute(
      path: Routes.journalDetail,
      builder: (context, state) =>
          const Scaffold(body: Text('detail-route-placeholder')),
    ),
    GoRoute(
      path: Routes.journalCompose,
      builder: (context, state) =>
          const Scaffold(body: Text('compose-route-placeholder')),
    ),
    GoRoute(
      path: Routes.journalPin,
      builder: (context, state) =>
          const Scaffold(body: Text('pin-route-placeholder')),
    ),
  ],
);

void main() {
  testWidgets('entering the journal list resets to the Chronicle tab', (
    tester,
  ) async {
    final bloc = JournalListBloc(_FakeJournalRepository());
    addTearDown(bloc.close);

    bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
    await bloc.stream.firstWhere(
      (state) => state.tab == JournalListTab.calendar,
    );

    await tester.pumpWidget(_harness(bloc));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(bloc.state.tab, JournalListTab.chronicle);
  });

  testWidgets('tapping an entry navigates to the detail route (PR6 wiring)', (
    tester,
  ) async {
    final entry = _entry('a');
    final repo = _FakeJournalRepository(
      entriesPage1: JournalEntryPage(
        entries: [entry],
        page: 1,
        limit: 20,
        total: 1,
        totalPages: 1,
        hasNextPage: false,
        hasPrevPage: false,
      ),
    );
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);
    final router = _listRouter(bloc);

    await tester.pumpWidget(_routerHarness(bloc, router));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(NavJournalKey.entryCard('a')));
    await tester.pumpAndSettle();

    expect(find.text('detail-route-placeholder'), findsOneWidget);
  });

  testWidgets(
    'tapping the empty-state CTA navigates to the compose route (PR6 wiring)',
    (tester) async {
      final repo = _FakeJournalRepository(
        entriesPage1: const JournalEntryPage(
          entries: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
          hasNextPage: false,
          hasPrevPage: false,
        ),
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);
      final router = _listRouter(bloc);

      await tester.pumpWidget(_routerHarness(bloc, router));
      await tester.pump();
      await tester.pump();

      await tester.ensureVisible(find.byKey(NavJournalKey.emptyCta));
      await tester.tap(find.byKey(NavJournalKey.emptyCta));
      await tester.pumpAndSettle();

      expect(find.text('compose-route-placeholder'), findsOneWidget);
    },
  );

  testWidgets('shows the Chronicle List entries with their title', (
    tester,
  ) async {
    // Supersedes audit D-2: the list and calendar cards are one widget now,
    // and it renders the title on both surfaces (see
    // journal_entry_list_card_test.dart).
    final repo = _FakeJournalRepository(
      entriesPage1: JournalEntryPage(
        entries: [_entry('a', title: 'Evening reflection')],
        page: 1,
        limit: 20,
        total: 1,
        totalPages: 1,
        hasNextPage: false,
        hasPrevPage: false,
      ),
    );
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(find.byKey(NavJournalKey.entryCard('a')), findsOneWidget);
    expect(find.text('Evening reflection'), findsOneWidget);
    expect(find.textContaining('Body preview for a'), findsOneWidget);
  });

  testWidgets('shows the empty state when there are no entries', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(
      entriesPage1: const JournalEntryPage(
        entries: [],
        page: 1,
        limit: 20,
        total: 0,
        totalPages: 0,
        hasNextPage: false,
        hasPrevPage: false,
      ),
    );
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.emptyState), findsOneWidget);
  });

  testWidgets(
    'switching to Time Wheel renders the calendar grid and selecting a day '
    'with an entry shows its title (Q-15 fallback covered at card level)',
    (tester) async {
      final today = DateTime.now();
      final selectedDay = DateTime(today.year, today.month, 12);
      final repo = _FakeJournalRepository(
        entriesPage1: const JournalEntryPage(
          entries: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
          hasNextPage: false,
          hasPrevPage: false,
        ),
        calendarDays: [
          JournalCalendarDay(
            day:
                '${selectedDay.year}-${selectedDay.month.toString().padLeft(2, '0')}-'
                '${selectedDay.day.toString().padLeft(2, '0')}',
            hasJournal: true,
          ),
        ],
        dayEntries: {
          '${selectedDay.year}-${selectedDay.month.toString().padLeft(2, '0')}-'
              '${selectedDay.day.toString().padLeft(2, '0')}': [
            _entry('cal-1', title: 'Moon notes'),
          ],
        },
      );
      final bloc = JournalListBloc(repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(_harness(bloc));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byKey(NavJournalKey.tabTimeWheel));
      await tester.pump();
      await tester.pump();

      expect(find.byKey(NavJournalKey.calendarMonth), findsOneWidget);

      await tester.tap(find.byKey(NavJournalKey.calendarDay(selectedDay)));
      await tester.pump();
      await tester.pump();

      expect(find.text('Moon notes'), findsOneWidget);
    },
  );

  testWidgets('selecting a day with no entries shows the day-empty message', (
    tester,
  ) async {
    final today = DateTime.now();
    final selectedDay = DateTime(today.year, today.month, 3);
    final repo = _FakeJournalRepository(
      entriesPage1: const JournalEntryPage(
        entries: [],
        page: 1,
        limit: 20,
        total: 0,
        totalPages: 0,
        hasNextPage: false,
        hasPrevPage: false,
      ),
    );
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(NavJournalKey.tabTimeWheel));
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(NavJournalKey.calendarDay(selectedDay)));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.calendarDayEntriesEmpty), findsOneWidget);
  });

  testWidgets('an event-only day draws no marker yet (design pending)', (
    tester,
  ) async {
    // Mục 7 Phần A opens the CONTRACT only. Two gaps keep the marker
    // unrendered, and neither belongs to this layer:
    //  - Figma `341:10344` draws only the journal star — no event marker
    //    design exists;
    //  - nothing on the backend writes `calendar_days.has_event`, so the flag
    //    is always false in practice.
    // This spec pins the decision so the gap stays visible: when a design
    // lands, it should fail and be replaced by a real marker assertion.
    final today = DateTime.now();
    final eventDay = DateTime(today.year, today.month, 14);
    final repo = _FakeJournalRepository(
      entriesPage1: const JournalEntryPage(
        entries: [],
        page: 1,
        limit: 20,
        total: 0,
        totalPages: 0,
        hasNextPage: false,
        hasPrevPage: false,
      ),
      calendarDays: [
        JournalCalendarDay(
          day:
              '${eventDay.year}-${eventDay.month.toString().padLeft(2, '0')}-'
              '${eventDay.day.toString().padLeft(2, '0')}',
          hasJournal: false,
          hasEvent: true,
        ),
      ],
    );
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavJournalKey.tabTimeWheel));
    await tester.pumpAndSettle();

    // The day renders and is selectable; it simply carries no marker of its
    // own. `hasJournalDays` is what drives the star, and an event-only day is
    // deliberately absent from it.
    final cell = find.byKey(NavJournalKey.calendarDay(eventDay));
    expect(cell, findsOneWidget);
    final month = tester.widget<AppCalendarMonth>(
      find.byKey(NavJournalKey.calendarMonth),
    );
    expect(month.hasJournalDays, isEmpty);
  });

  testWidgets('a re-locked list pushes the PIN route instead of a blank body', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(entriesError: _relockError);
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);
    final router = _listRouter(bloc);

    await tester.pumpWidget(_routerHarness(bloc, router));
    await tester.pumpAndSettle();

    expect(find.text('pin-route-placeholder'), findsOneWidget);
  });

  testWidgets('an ordinary list failure shows an error with a retry button', (
    tester,
  ) async {
    // Before this, `isFailure` fell through to SizedBox.shrink() — a blank
    // body with nothing to tap and no way to recover.
    final repo = _FakeJournalRepository(entriesError: _serverError);
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();

    expect(find.byKey(NavJournalKey.listError), findsOneWidget);

    final retry = find.byKey(NavJournalKey.listRetryButton);
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    // The retry actually re-issues the request rather than only clearing.
    expect(repo.getEntriesCalls, 2);
  });

  testWidgets('an ordinary calendar failure shows an error with a retry', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(calendarError: _serverError);
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(NavJournalKey.tabTimeWheel));
    await tester.pumpAndSettle();

    expect(find.byKey(NavJournalKey.calendarError), findsOneWidget);

    await tester.tap(find.byKey(NavJournalKey.calendarRetryButton));
    await tester.pumpAndSettle();
    expect(repo.calendarMonthCalls, 2);
  });
}

final class _FakeJournalRepository implements IJournalRepository {
  @override
  void clearLease() {}

  @override
  Future<DateTime> keepalive() async => DateTime.now().toUtc();

  @override
  Future<void> lock() async {}

  _FakeJournalRepository({
    this.entriesPage1,
    this.entriesError,
    this.calendarError,
    this.calendarDays = const [],
    this.dayEntries = const {},
  });

  final JournalEntryPage? entriesPage1;
  final ApiException? entriesError;
  final ApiException? calendarError;
  final List<JournalCalendarDay> calendarDays;
  final Map<String, List<JournalEntry>> dayEntries;

  int getEntriesCalls = 0;
  int calendarMonthCalls = 0;

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    if (day == null) getEntriesCalls++;
    if (day == null && entriesError != null) throw entriesError!;
    if (day != null) {
      final entries = dayEntries[day] ?? const <JournalEntry>[];
      return JournalEntryPage(
        entries: entries,
        page: 1,
        limit: limit,
        total: entries.length,
        totalPages: 1,
        hasNextPage: false,
        hasPrevPage: false,
      );
    }
    return entriesPage1 ??
        const JournalEntryPage(
          entries: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
          hasNextPage: false,
          hasPrevPage: false,
        );
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async {
    calendarMonthCalls++;
    if (calendarError != null) throw calendarError!;
    return calendarDays;
  }

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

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
  Future<JournalEntry> createEntry({required String body, String? title}) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteEntry(String id) => throw UnimplementedError();

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();

  @override
  Future<JournalPinStatus> getPinStatus() {
    throw UnimplementedError();
  }

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) {
    throw UnimplementedError();
  }
}
