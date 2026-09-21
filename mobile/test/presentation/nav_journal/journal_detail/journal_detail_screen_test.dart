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
import 'package:lifelight/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_detail/journal_detail_screen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

JournalEntry _entry() => JournalEntry(
  id: 'entry-1',
  calendarDayId: 'day-1',
  body: 'It was a good day.',
  title: 'My day',
  entryTimestamp: DateTime(2026, 3, 14, 9, 30),
  createdAt: DateTime(2026, 3, 14, 9, 30),
  updatedAt: DateTime(2026, 3, 14, 9, 30),
);

void main() {
  setUp(() {
    // Without a phone-sized view the test renders at the default 2400x1800,
    // where `.w`-scaled widths land far outside a real screen and modal
    // buttons stop being hit-testable.
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('renders the given entry without calling the repository', (
    tester,
  ) async {
    final repo = _FakeJournalRepository();
    await _pumpDetail(tester, repository: repo, entry: _entry());

    expect(find.byKey(NavJournalKey.detailTitle), findsOneWidget);
    expect(find.byKey(NavJournalKey.detailBody), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(NavJournalKey.detailTitle)).data,
      'My day',
    );
    expect(
      tester.widget<Text>(find.byKey(NavJournalKey.detailBody)).data,
      'It was a good day.',
    );
    expect(repo.getEntriesCalls, 0);
  });

  testWidgets('the more button opens the delete-confirm modal', (tester) async {
    await _pumpDetail(
      tester,
      repository: _FakeJournalRepository(),
      entry: _entry(),
    );

    await tester.tap(find.byKey(NavJournalKey.detailMoreButton));
    await tester.pumpAndSettle();

    expect(find.byKey(NavJournalKey.deleteConfirmModal), findsOneWidget);
    expect(find.byKey(NavJournalKey.deleteConfirmCta), findsOneWidget);
  });

  testWidgets('confirming delete removes the entry and pops', (tester) async {
    final repo = _FakeJournalRepository();
    await _pumpDetail(tester, repository: repo, entry: _entry());

    await tester.tap(find.byKey(NavJournalKey.detailMoreButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavJournalKey.deleteConfirmCta));
    await tester.pumpAndSettle();

    expect(repo.deleteCalls, 1);
    expect(repo.lastDeleteId, 'entry-1');
    expect(find.byKey(NavJournalKey.detailScreen), findsNothing);
  });

  testWidgets('tapping edit journal opens the compose screen in edit mode', (
    tester,
  ) async {
    await _pumpDetail(
      tester,
      repository: _FakeJournalRepository(),
      entry: _entry(),
    );

    await tester.tap(find.byKey(NavJournalKey.detailEditButton));
    await tester.pumpAndSettle();

    expect(find.text('compose-route-placeholder'), findsOneWidget);
  });
}

Future<GoRouter> _pumpDetail(
  WidgetTester tester, {
  required IJournalRepository repository,
  required JournalEntry entry,
}) async {
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) =>
            const Scaffold(body: Text('home-route-placeholder')),
      ),
      GoRoute(
        path: Routes.journalDetail,
        builder: (context, state) => BlocProvider<JournalComposeBloc>(
          create: (_) => JournalComposeBloc(repository),
          child: JournalDetailScreen(entry: state.extra! as JournalEntry),
        ),
      ),
      GoRoute(
        path: Routes.journalCompose,
        builder: (context, state) =>
            const Scaffold(body: Text('compose-route-placeholder')),
      ),
    ],
  );

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  router.push(Routes.journalDetail, extra: entry);
  await tester.pumpAndSettle();
  return router;
}

final class _FakeJournalRepository implements IJournalRepository {
  int getEntriesCalls = 0;
  int deleteCalls = 0;
  String? lastDeleteId;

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
  Future<void> deleteEntry(String id) async {
    deleteCalls++;
    lastDeleteId = id;
  }

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) =>
      throw UnimplementedError();

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    getEntriesCalls++;
    throw UnimplementedError();
  }

  @override
  Future<void> resetPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<bool> toggleAiOptin() => throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();
}
