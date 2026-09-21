// Visual-capture harness for the Flow G list/calendar handoff (G-10..G-13).
//
//   flutter test test/visual/journal_list_render.dart --dart-define=listScreen=list
//
// Writes .ui-workspace/journal-flow-g/app_screenshots/<node>.png at the same
// size as each Figma reference, so compare_screenshots.py can diff them
// without rescaling either side. Note the calendar frames are NOT 844 tall:
// 363:12018 is 906 and 341:10344 is 864.
//
// The screen is driven through the REAL JournalListBloc with a stub
// repository, so a capture cannot show a state the bloc would never produce.
//
// Not an acceptance test: behaviour lives in test/presentation/nav_journal/.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart' show svg;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/entities/journal_entry_page.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/journal_list_screen.dart';

const _boundary = ValueKey<String>('journalList.captureBoundary');

/// Figma node id + canvas height per screen (audit §1.2). The calendar frames
/// are taller than the phone canvas the other screens use.
const _nodeFor = <String, String>{
  'list': '332_9769',
  'listEmpty': '363_11819',
  'calendarEmpty': '363_12018',
  'calendar': '341_10344',
};
const _heightFor = <String, double>{
  'list': 844,
  'listEmpty': 844,
  'calendarEmpty': 906,
  'calendar': 864,
};

/// A fixed date so captures are byte-stable across runs.
final _fixedNow = DateTime(2026, 10, 19, 6, 45);

/// The month the Figma calendar references were exported showing.
final _referenceMonth = DateTime(2026, 10);

JournalEntry _entry(int index) => JournalEntry(
  id: 'entry-$index',
  calendarDayId: 'day-$index',
  body:
      'Solitary shadows stretch across the evening sky, and the quiet '
      'settles in for the night.',
  title: index.isEven ? 'Evening Reflection' : null,
  entryTimestamp: _fixedNow.subtract(Duration(days: index)),
  createdAt: _fixedNow.subtract(Duration(days: index)),
  updatedAt: _fixedNow.subtract(Duration(days: index)),
);

void main() {
  setUpAll(() async {
    for (final family in const <String, String>{
      'Lora': 'assets/fonts/Lora-Variable.ttf',
      'Manjari': 'assets/fonts/Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(family.key)
        ..addFont(
          File(
            family.value,
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  testWidgets('renders the selected list screen to a PNG', (tester) async {
    const screen = String.fromEnvironment('listScreen', defaultValue: 'list');
    final height = _heightFor[screen]!;

    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    view.physicalSize = Size(390 * 2, height * 2);
    // SafeArea must subtract the same chrome the Figma frames budget for,
    // otherwise every element sits 44dp high (learned the hard way in PR4).
    view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      view.resetViewPadding();
      view.resetPadding();
    });

    const hasEntries = screen == 'list' || screen == 'calendar';
    final bloc = JournalListBloc(
      _StubJournalRepository(
        entries: hasEntries
            ? List<JournalEntry>.generate(4, _entry)
            : const <JournalEntry>[],
        calendarDays: screen == 'calendar'
            ? <JournalCalendarDay>[
                // The stars Figma `341:10344` draws: Oct 2 and Oct 6.
                const JournalCalendarDay(day: '2026-10-02', hasJournal: true),
                const JournalCalendarDay(day: '2026-10-06', hasJournal: true),
              ]
            : const <JournalCalendarDay>[],
      ),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: Size(390, height),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          // The screens read copy through the context-free `l10n` getter,
          // which resolves AppLocalizations from the root navigator.
          navigatorKey: rootNavigatorKey,
          // These screens are tab content, not whole screens: HomeScaffold
          // supplies the full-bleed background, the SafeArea and the bottom
          // nav (see lib/common/scaffold/home_scaffold.dart). Reproduce that
          // host here, or the body gets the entire canvas and overflows past
          // where the nav bar would be.
          home: RepaintBoundary(
            key: _boundary,
            child: HomeScaffold(
              selectedIndex: AppBottomNavDestination.journal.index,
              onNavigationTap: (_) {},
              body: BlocProvider<JournalListBloc>.value(
                value: bloc,
                child: const JournalListScreen(),
              ),
            ),
          ),
        ),
      ),
    );

    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    // The calendar screens live behind the Time Wheel tab.
    if (screen == 'calendar' || screen == 'calendarEmpty') {
      bloc.add(const JournalListEvent.tabChanged(JournalListTab.calendar));
      for (var frame = 0; frame < 8; frame++) {
        await tester.pump(const Duration(milliseconds: 32));
      }

      // The bloc opens on the real current month, but the references were
      // exported showing October 2026. Step to it so the grid, the weekday
      // offsets and the month label match what the capture is compared
      // against — otherwise the diff reports a different calendar, not a
      // layout difference.
      final now = DateTime.now();
      final delta =
          (_referenceMonth.year - now.year) * 12 +
          (_referenceMonth.month - now.month);
      if (delta != 0) {
        bloc.add(JournalListEvent.calendarMonthChanged(delta));
        for (var frame = 0; frame < 8; frame++) {
          await tester.pump(const Duration(milliseconds: 32));
        }
      }
      if (screen == 'calendar') {
        // Figma selects Oct 14 and labels the section `Oct 14, 2026`.
        bloc.add(JournalListEvent.calendarDaySelected(DateTime(2026, 10, 14)));
        for (var frame = 0; frame < 8; frame++) {
          await tester.pump(const Duration(milliseconds: 32));
        }
      }
    }

    // Image and SVG decoding resolve off the fake async zone; runAsync lets
    // those real futures complete so artwork actually appears.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundary),
    );
    final image = boundary.toImageSync(pixelRatio: 2);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();

    final file = File(
      '../.ui-workspace/journal-flow-g/app_screenshots/${_nodeFor[screen]}.png',
    )..parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());

    expect(file.existsSync(), isTrue);
    svg.cache.clear();
  });
}

final class _StubJournalRepository implements IJournalRepository {
  _StubJournalRepository({required this.entries, required this.calendarDays});

  final List<JournalEntry> entries;
  final List<JournalCalendarDay> calendarDays;

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) async => JournalEntryPage(
    // Figma `341:10344` shows the selected day holding a single entry, so a
    // day-filtered read returns one — otherwise the capture stacks four
    // cards against a reference that draws one and the diff reports a
    // content difference rather than a layout one.
    entries: day == null ? entries : entries.take(1).toList(),
    page: page,
    limit: limit,
    total: entries.length,
    totalPages: 1,
    hasNextPage: false,
    hasPrevPage: false,
  );

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) async =>
      calendarDays;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} not used by capture');
}
