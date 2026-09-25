import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_calendar_month/widgets/app_calendar_day_cell.dart';
import 'package:lifelight/core/theme/app_theme.dart';

Widget _wrap(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) =>
      MaterialApp(theme: AppTheme.western, home: Scaffold(body: child)),
);

void main() {
  testWidgets('renders the day-of-month number', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AppCalendarDayCell(
          day: 19,
          isCurrentMonth: true,
          isToday: false,
          isSelected: false,
          hasJournal: false,
        ),
      ),
    );

    expect(find.text('19'), findsOneWidget);
  });

  testWidgets('shows the star marker only when hasJournal is true', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const AppCalendarDayCell(
          day: 5,
          isCurrentMonth: true,
          isToday: false,
          isSelected: false,
          hasJournal: true,
          journalMarkerKey: ValueKey('star'),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('star')), findsOneWidget);
  });

  testWidgets('hides the star marker when hasJournal is false', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const AppCalendarDayCell(
          day: 5,
          isCurrentMonth: true,
          isToday: false,
          isSelected: false,
          hasJournal: false,
          journalMarkerKey: ValueKey('star'),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('star')), findsNothing);
  });

  testWidgets('reports a tap with onTap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        AppCalendarDayCell(
          key: const ValueKey('cell'),
          day: 3,
          isCurrentMonth: true,
          isToday: false,
          isSelected: false,
          hasJournal: false,
          onTap: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('cell')));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets(
    'composes hasJournal with selected and today rather than forking a '
    'widget per Figma variant — Figma does not draw this combination, but '
    'the calendar can legitimately select today\'s date once it has an entry',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppCalendarDayCell(
            day: 19,
            isCurrentMonth: true,
            isToday: true,
            isSelected: true,
            hasJournal: true,
            journalMarkerKey: ValueKey('star'),
            todayMarkerKey: ValueKey('today-frame'),
          ),
        ),
      );

      expect(find.text('19'), findsOneWidget);
      expect(find.byKey(const ValueKey('star')), findsOneWidget);
      expect(find.byKey(const ValueKey('today-frame')), findsOneWidget);
    },
  );
}
