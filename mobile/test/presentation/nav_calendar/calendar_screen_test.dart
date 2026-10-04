import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/calendar_screen.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:lifelight/presentation/nav_journal/cubit/journal_tab_cubit.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// October 2026, with the 24th as today — the month Figma draws.
final _now = DateTime(2026, 10, 24, 9, 41);

void main() {
  late AppLocalizations en;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('opens on Personalized Calendar under the month grid', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_Harness());
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(AppBarWrapperKey.title)).data,
      en.calendarTitle,
    );
    expect(find.byKey(CalendarKey.month), findsOneWidget);
    expect(find.byKey(CalendarKey.personalizedView), findsOneWidget);
    expect(find.byKey(CalendarKey.journalView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Personalized Calendar lists the day\'s lucky and unlucky hours '
      'above Ask Priest', (tester) async {
    _setViewport(tester);
    await tester.pumpWidget(_Harness());
    await tester.pump();

    expect(find.byKey(CalendarKey.timeWindow('w1')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(CalendarKey.timeWindowRange('w1'))).data,
      '10:55 – 11:55',
    );
    // The badge's text is baked into its artwork, so a screen reader reads
    // the window's polarity from the badge's label, as part of its row.
    expect(
      tester.getSemantics(find.byKey(CalendarKey.timeWindow('w3'))).label,
      startsWith('${en.calendarWindowBadLuck}\n13:40 – 14:55'),
    );
    final askPriest = find.byKey(CalendarKey.askPriest);
    await tester.dragUntilVisible(
      askPriest,
      find.byKey(CalendarKey.personalizedView),
      const Offset(0, -200),
    );
    expect(askPriest, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ask Priest opens a conversation draft quoting the shown day', (
    tester,
  ) async {
    _setViewport(tester);
    Object? draftExtra;
    final router = GoRouter(
      initialLocation: '/calendar',
      routes: [
        GoRoute(path: '/calendar', builder: (context, state) => _Harness()),
        GoRoute(
          path: Routes.conversationDraft,
          builder: (context, state) {
            draftExtra = state.extra;
            return const Scaffold(key: _draftKey);
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(_RoutedApp(router));
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.day(DateTime(2026, 10, 14))));
    await tester.pump();
    final askPriest = find.byKey(CalendarKey.askPriest);
    await tester.dragUntilVisible(
      askPriest,
      find.byKey(CalendarKey.personalizedView),
      const Offset(0, -200),
    );
    await tester.ensureVisible(askPriest);
    await tester.pumpAndSettle();
    await tester.tap(askPriest);
    await tester.pumpAndSettle();

    expect(find.byKey(_draftKey), findsOneWidget);
    final args = draftExtra! as ConversationDraftArgs;
    expect(args.transit, isNull);
    expect(args.quote, startsWith('14/10/2026\n10:55 – 11:55'));
  });

  testWidgets('switching to Journal builds nothing of the journal before the '
      'PIN lets the visit in', (tester) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.journalTab));
    await tester.pump();

    expect(harness.calendar.state.tab, CalendarTab.journal);
    expect(find.byKey(CalendarKey.journalView), findsOneWidget);
    expect(find.byKey(NavJournalKey.shellLoading), findsOneWidget);
    expect(find.byKey(NavJournalKey.listScreen), findsNothing);
    expect(harness.repository.getEntriesCalls, 0);
    expect(harness.repository.calendarMonths, isEmpty);
  });

  testWidgets('an unlocked Journal shows the entries and stars the days that '
      'have one', (tester) async {
    _setViewport(tester);
    final harness = _Harness(tab: CalendarTab.journal, unlocked: true);
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    expect(find.byKey(NavJournalKey.listScreen), findsOneWidget);
    expect(harness.repository.calendarMonths, ['2026-10']);
    expect(
      find.byKey(CalendarKey.journalMarker(DateTime(2026, 10, 14))),
      findsOneWidget,
    );
    expect(
      find.byKey(CalendarKey.journalMarker(DateTime(2026, 10, 15))),
      findsNothing,
    );
  });

  testWidgets('Personalized Calendar never shows the journal\'s markers', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness(tab: CalendarTab.journal, unlocked: true);
    await tester.pumpWidget(harness);
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.personalizedTab));
    await tester.pump();

    expect(
      find.byKey(CalendarKey.journalMarker(DateTime(2026, 10, 14))),
      findsNothing,
    );
  });

  testWidgets('tapping a day picks it and tapping it again clears it', (
    tester,
  ) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();

    final day = find.byKey(CalendarKey.day(DateTime(2026, 10, 14)));
    await tester.tap(day);
    await tester.pump();
    expect(harness.calendar.state.selectedDay, DateTime(2026, 10, 14));

    await tester.tap(day);
    await tester.pump();
    expect(harness.calendar.state.selectedDay, isNull);
  });

  testWidgets('the chevrons turn the month', (tester) async {
    _setViewport(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness);
    await tester.pump();

    await tester.tap(find.byKey(CalendarKey.nextMonth));
    await tester.pump();
    expect(harness.calendar.state.month, DateTime(2026, 11));

    await tester.tap(find.byKey(CalendarKey.prevMonth));
    await tester.tap(find.byKey(CalendarKey.prevMonth));
    await tester.pump();
    expect(harness.calendar.state.month, DateTime(2026, 9));
  });
}

const _draftKey = ValueKey<String>('test.conversationDraft');

/// [_Harness]'s app shell driven by a router, for the Ask Priest push.
class _RoutedApp extends StatelessWidget {
  const _RoutedApp(this.router);

  final GoRouter router;

  @override
  Widget build(BuildContext context) => ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp.router(
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The Calendar with the state the home shell would give it.
// ignore: must_be_immutable
class _Harness extends StatelessWidget {
  _Harness({CalendarTab tab = CalendarTab.personalized, bool unlocked = false})
    : calendar = CalendarViewCubit(initialTab: tab, now: _now),
      gate = JournalTabCubit() {
    if (unlocked) gate.unlocked(gate.entered());
    journal = JournalListBloc(repository);
  }

  final repository = _JournalRepository();
  final CalendarViewCubit calendar;
  final JournalTabCubit gate;
  late final JournalListBloc journal;

  /// The Calendar under the shell's providers, without an app around it.
  Widget get screen => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: calendar),
      BlocProvider.value(value: gate),
      BlocProvider.value(value: journal),
    ],
    child: Scaffold(body: CalendarScreen(onJournalUnlock: () {})),
  );

  @override
  Widget build(BuildContext context) {
    // Inside a router the app already exists.
    if (Router.maybeOf(context) != null) return screen;
    return ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
  }
}

final class _JournalRepository implements IJournalRepository {
  int getEntriesCalls = 0;
  final calendarMonths = <String>[];

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async {
    getEntriesCalls++;
    return const JournalEntryPage(
      entries: <JournalEntry>[],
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
    return const [JournalCalendarDay(day: '2026-10-14', hasJournal: true)];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
