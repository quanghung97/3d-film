import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_calendar_month/app_calendar_month.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/common/widgets/keys/app_calendar_month_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

// Localization delegates are required, not optional decoration: the weekday
// header reads its labels from ARB (`journalCalendarWeekdaySu` …) via
// `AppLocalizations.of(context)!`, which throws without them.
Widget _wrap(Widget child, {Locale? locale}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('renders the localized month header', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AppCalendarMonth(
          month: DateTime(2026, 9),
          today: DateTime(2026, 9, 10),
          hasJournalDays: const {},
          selectedDay: null,
          onDaySelected: (_) {},
          onPrevMonth: () {},
          onNextMonth: () {},
        ),
      ),
    );

    expect(find.textContaining('September'), findsOneWidget);
    expect(find.textContaining('2026'), findsOneWidget);
    for (final label in ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('renders every day of the month exactly once', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AppCalendarMonth(
          month: DateTime(2026, 9),
          today: DateTime(2026, 9, 10),
          hasJournalDays: const {},
          selectedDay: null,
          onDaySelected: (_) {},
          onPrevMonth: () {},
          onNextMonth: () {},
        ),
      ),
    );

    // September 2026 has 30 days; each is rendered under a stable per-date
    // key even though adjacent leading/trailing days can share the same
    // day-of-month text (e.g. both August 30 and September 30 show "30").
    for (var day = 1; day <= 30; day++) {
      expect(
        find.byKey(
          ValueKey('calendar-day-${DateTime(2026, 9, day).toIso8601String()}'),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('tapping a day reports the tapped date', (tester) async {
    DateTime? tappedDay;
    await tester.pumpWidget(
      _wrap(
        AppCalendarMonth(
          month: DateTime(2026, 9),
          today: DateTime(2026, 9, 10),
          hasJournalDays: const {},
          selectedDay: null,
          onDaySelected: (day) => tappedDay = day,
          onPrevMonth: () {},
          onNextMonth: () {},
        ),
      ),
    );

    await tester.tap(find.text('19').first);
    await tester.pump();

    expect(tappedDay, DateTime(2026, 9, 19));
  });

  testWidgets('prev/next chevrons call their callbacks', (tester) async {
    var prevCalls = 0;
    var nextCalls = 0;
    await tester.pumpWidget(
      _wrap(
        AppCalendarMonth(
          month: DateTime(2026, 9),
          today: DateTime(2026, 9, 10),
          hasJournalDays: const {},
          selectedDay: null,
          onDaySelected: (_) {},
          onPrevMonth: () => prevCalls++,
          onNextMonth: () => nextCalls++,
          prevMonthKey: const ValueKey('prev'),
          nextMonthKey: const ValueKey('next'),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('prev')));
    await tester.tap(find.byKey(const ValueKey('next')));
    await tester.pump();

    expect(prevCalls, 1);
    expect(nextCalls, 1);
  });

  group('day status', () {
    final statuses = {
      DateTime(2026, 9, 10): AstrologyTag.supportive,
      DateTime(2026, 9, 12): AstrologyTag.caution,
      // Adjacent-month day shown in the grid; must not be decorated.
      DateTime(2026, 8, 31): AstrologyTag.neutral,
    };

    Widget month({
      DateTime? selectedDay,
      List<(DateTime, AstrologyTag)>? calls,
    }) => AppCalendarMonth(
      month: DateTime(2026, 9),
      today: DateTime(2026, 9, 10),
      hasJournalDays: const {},
      selectedDay: selectedDay,
      onDaySelected: (_) {},
      onPrevMonth: () {},
      onNextMonth: () {},
      markerBuilder: (context, day) {
        final status = statuses[day];
        if (status == null) return null;
        calls?.add((day, status));
        return Semantics(
          container: true,
          key: AppCalendarMonthKey.statusMarker(day),
          label: '${status.name} ${day.day}',
          child: const SizedBox(width: 4, height: 4),
        );
      },
    );

    Future<void> pumpMonth(WidgetTester tester, Widget child) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(child));
    }

    testWidgets('shows a dot only on known current-month days', (tester) async {
      await pumpMonth(tester, month());

      expect(
        find.byKey(AppCalendarMonthKey.statusMarker(DateTime(2026, 9, 10))),
        findsOneWidget,
      );
      expect(
        find.byKey(AppCalendarMonthKey.statusMarker(DateTime(2026, 9, 12))),
        findsOneWidget,
      );
      // Missing status: no default neutral dot.
      expect(
        find.byKey(AppCalendarMonthKey.statusMarker(DateTime(2026, 9, 11))),
        findsNothing,
      );
      // Adjacent-month day, even though the map knows it.
      expect(
        find.byKey(AppCalendarMonthKey.statusMarker(DateTime(2026, 8, 31))),
        findsNothing,
      );
    });

    testWidgets('keeps the dot on a day that is selected and today', (
      tester,
    ) async {
      await pumpMonth(tester, month(selectedDay: DateTime(2026, 9, 10)));

      expect(
        find.byKey(AppCalendarMonthKey.statusMarker(DateTime(2026, 9, 10))),
        findsOneWidget,
      );
    });

    testWidgets('asks the caller for labels of known current-month days only', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = <(DateTime, AstrologyTag)>[];
      await pumpMonth(tester, month(calls: calls));

      final dot = find.byKey(
        AppCalendarMonthKey.statusMarker(DateTime(2026, 9, 12)),
      );
      expect(tester.getSemantics(dot).label, 'caution 12');
      expect(calls.map((c) => c.$1.month).toSet(), {9});
      handle.dispose();
    });
  });

  group('header', () {
    testWidgets('centres the month label between the prev/next chevrons', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          AppCalendarMonth(
            month: DateTime(2026, 9),
            today: DateTime(2026, 9, 10),
            hasJournalDays: const {},
            selectedDay: null,
            onDaySelected: (_) {},
            onPrevMonth: () {},
            onNextMonth: () {},
          ),
        ),
      );

      final header = tester.getRect(find.byKey(AppCalendarMonthKey.header));
      final prev = tester.getRect(find.byKey(AppCalendarMonthKey.prevMonth));
      final label = tester.getRect(find.byKey(AppCalendarMonthKey.monthLabel));
      final next = tester.getRect(find.byKey(AppCalendarMonthKey.nextMonth));

      expect(prev.right, lessThanOrEqualTo(label.left + 0.01));
      expect(label.right, lessThanOrEqualTo(next.left + 0.01));
      expect(label.center.dx, closeTo(header.center.dx, 1));
      // Natural-width label: no wrapping, and the group never exceeds the
      // header (Figma `2174:26659` draws 184pt only for October's text).
      expect(label.width, greaterThanOrEqualTo(128));
      expect(label.height, lessThan(30));
      expect(prev.left, greaterThanOrEqualTo(header.left));
      expect(next.right, lessThanOrEqualTo(header.right));
      expect(
        (prev.left - header.left) - (header.right - next.right),
        closeTo(0, 1),
      );
      expect(label.height, lessThan(30));
    });

    testWidgets(
      'formats the month with the consuming locale, not the global one',
      (tester) async {
        final previous = Intl.defaultLocale;
        Intl.defaultLocale = 'en';
        addTearDown(() => Intl.defaultLocale = previous);
        await tester.pumpWidget(
          _wrap(
            AppCalendarMonth(
              month: DateTime(2026, 9),
              today: DateTime(2026, 9, 10),
              hasJournalDays: const {},
              selectedDay: null,
              onDaySelected: (_) {},
              onPrevMonth: () {},
              onNextMonth: () {},
            ),
            locale: const Locale('vi'),
          ),
        );

        final label = tester.widget<Text>(
          find.byKey(AppCalendarMonthKey.monthLabel),
        );
        expect(label.data, DateFormat.yMMMM('vi').format(DateTime(2026, 9)));
        expect(
          label.data,
          isNot(DateFormat.yMMMM('en').format(DateTime(2026, 9))),
        );
      },
    );
  });
}
