import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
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
const _relockError = AppFailure(AppFailureReason.journalUnlockRequired);

/// An ordinary failure — must render a recoverable error, not the PIN route.
const _serverError = AppFailure(AppFailureReason.internalServerError);

/// The month the Calendar shows above the journal in these specs.
final _month = DateTime(2026, 9);

/// Stands in for the Calendar: it supplies the shown month and picked day,
/// and a spec changes them through these notifiers.
Widget _harness(
  JournalListBloc bloc, {
  ValueNotifier<DateTime>? month,
  ValueNotifier<DateTime?>? selectedDay,
}) {
  final shownMonth = month ?? ValueNotifier(_month);
  final pickedDay = selectedDay ?? ValueNotifier<DateTime?>(null);
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: AppTheme.western,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider.value(
        value: bloc,
        child: Scaffold(
          body: ListenableBuilder(
            listenable: Listenable.merge([shownMonth, pickedDay]),
            builder: (context, _) => JournalListScreen(
              month: shownMonth.value,
              selectedDay: pickedDay.value,
            ),
          ),
        ),
      ),
    ),
  );
}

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
        child: Scaffold(body: JournalListScreen(month: _month)),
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

JournalEntryPage _page(List<JournalEntry> entries) => JournalEntryPage(
  entries: entries,
  page: 1,
  limit: 20,
  total: entries.length,
  totalPages: entries.isEmpty ? 0 : 1,
  hasNextPage: false,
  hasPrevPage: false,
);

void main() {
  testWidgets('opens on every entry and loads the shown month\'s markers', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(entriesPage1: _page([_entry('a')]));
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(_harness(bloc));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(find.byKey(NavJournalKey.entryCard('a')), findsOneWidget);
    expect(repo.getEntriesCalls, 1);
    expect(repo.calendarMonths, ['2026-09']);
  });

  testWidgets('tapping an entry navigates to the detail route (PR6 wiring)', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(entriesPage1: _page([_entry('a')]));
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

  testWidgets('the write button after the entries opens the compose route', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(entriesPage1: _page([_entry('a')]));
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);
    final router = _listRouter(bloc);

    await tester.pumpWidget(_routerHarness(bloc, router));
    await tester.pump();
    await tester.pump();

    final write = find.byKey(NavJournalKey.writeCta);
    await tester.ensureVisible(write);
    await tester.tap(write);
    await tester.pumpAndSettle();

    expect(find.text('compose-route-placeholder'), findsOneWidget);
  });

  testWidgets('the empty-state CTA navigates to the compose route', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(entriesPage1: _page(const []));
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);
    final router = _listRouter(bloc);

    await tester.pumpWidget(_routerHarness(bloc, router));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.emptyState), findsOneWidget);
    await tester.tap(find.byKey(NavJournalKey.emptyCta));
    await tester.pumpAndSettle();

    expect(find.text('compose-route-placeholder'), findsOneWidget);
  });

  testWidgets('a picked day shows only that day\'s entries', (tester) async {
    final repo = _FakeJournalRepository(
      entriesPage1: _page([_entry('a', title: 'Older entry')]),
      dayEntries: {
        '2026-09-12': [_entry('cal-1', title: 'Moon notes')],
      },
    );
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _harness(bloc, selectedDay: ValueNotifier(DateTime(2026, 9, 12))),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.entryCard('cal-1')), findsOneWidget);
    expect(find.byKey(NavJournalKey.entryCard('a')), findsNothing);
    expect(find.byKey(NavJournalKey.writeCta), findsOneWidget);
  });

  testWidgets('clearing the pick returns to every entry', (tester) async {
    final repo = _FakeJournalRepository(
      entriesPage1: _page([_entry('a', title: 'Older entry')]),
      dayEntries: {
        '2026-09-12': [_entry('cal-1', title: 'Moon notes')],
      },
    );
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);
    final pickedDay = ValueNotifier<DateTime?>(DateTime(2026, 9, 12));
    addTearDown(pickedDay.dispose);

    await tester.pumpWidget(_harness(bloc, selectedDay: pickedDay));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(NavJournalKey.entryCard('cal-1')), findsOneWidget);

    pickedDay.value = null;
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.entryCard('a')), findsOneWidget);
    expect(find.byKey(NavJournalKey.entryCard('cal-1')), findsNothing);
    expect(bloc.state.selectedDay, isNull);
  });

  testWidgets('a picked day with no entries says so, under the write button', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(entriesPage1: _page([_entry('a')]));
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      _harness(bloc, selectedDay: ValueNotifier(DateTime(2026, 9, 3))),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.calendarDayEntriesEmpty), findsOneWidget);
    expect(find.byKey(NavJournalKey.writeCta), findsOneWidget);
  });

  testWidgets('turning the Calendar\'s month loads that month\'s markers', (
    tester,
  ) async {
    final repo = _FakeJournalRepository(entriesPage1: _page([_entry('a')]));
    final bloc = JournalListBloc(repo);
    addTearDown(bloc.close);
    final month = ValueNotifier(DateTime(2026, 9));
    addTearDown(month.dispose);

    await tester.pumpWidget(_harness(bloc, month: month));
    await tester.pump();

    month.value = DateTime(2026, 10);
    await tester.pump();
    await tester.pump();

    expect(repo.calendarMonths, ['2026-09', '2026-10']);
    expect(repo.getEntriesCalls, 1, reason: 'the entries do not reload');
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
    this.dayEntries = const {},
  });

  final JournalEntryPage? entriesPage1;
  final AppFailure? entriesError;
  final Map<String, List<JournalEntry>> dayEntries;

  int getEntriesCalls = 0;
  final calendarMonths = <String>[];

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
    calendarMonths.add(month);
    return const [];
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
