import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_calendar_month/app_calendar_month.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

// Localization delegates are required, not optional decoration: the weekday
// header reads its labels from ARB (`journalCalendarWeekdaySu` …) via
// `AppLocalizations.of(context)!`, which throws without them.
Widget _wrap(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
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
}
