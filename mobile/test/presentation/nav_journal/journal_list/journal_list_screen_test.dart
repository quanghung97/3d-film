import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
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
  ],
);

void main() {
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

  testWidgets('shows the Chronicle List entries without any title (D-2)', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(
      entriesPage1: JournalEntryPage(
        entries: [_entry('a', title: 'Should not render')],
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
    expect(find.text('Should not render'), findsNothing);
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
}

final class _FakeJournalRepository implements IJournalRepository {
  _FakeJournalRepository({
    this.entriesPage1,
    this.calendarDays = const [],
    this.dayEntries = const {},
  });

  final JournalEntryPage? entriesPage1;
  final List<JournalCalendarDay> calendarDays;
  final Map<String, List<JournalEntry>> dayEntries;

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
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
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async =>
      calendarDays;

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<void> resetPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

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
  Future<bool> toggleAiOptin() => throw UnimplementedError();
}
