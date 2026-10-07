import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_calendar_month/widgets/app_calendar_day_cell.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_theme.dart';

Widget _wrap(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('a picked day fills a 32pt circle with the cream gradient', (
    tester,
  ) async {
    // Figma `calendar-type` selected (`363:12257`) on the Calendar tab.
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _wrap(
        const Center(
          child: AppCalendarDayCell(
            key: ValueKey('cell'),
            day: 14,
            isCurrentMonth: true,
            isToday: false,
            isSelected: true,
            hasJournal: false,
            journalSelectedItemKey: ValueKey('selected'),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const ValueKey('cell'))),
      const Size(32, 32),
    );
    final fill = tester.widget<Positioned>(
      find.byKey(const ValueKey('selected')),
    );
    final decoration = (fill.child as DecoratedBox).decoration as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.gradient, AppGradients.subtleCardBorder);
  });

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

  testWidgets('hides the star marker when hasJournal is false', (tester) async {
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

  group('the selected circle and today frame wrap what the cell shows', () {
    Future<Map<String, Rect>> pumpCell(
      WidgetTester tester, {
      required bool isToday,
      required bool isSelected,
      required bool hasJournal,
    }) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          Center(
            child: AppCalendarDayCell(
              day: 14,
              isCurrentMonth: true,
              isToday: isToday,
              isSelected: isSelected,
              hasJournal: hasJournal,
              journalMarkerKey: const ValueKey('star'),
              todayMarkerKey: const ValueKey('today-frame'),
              journalSelectedItemKey: const ValueKey('selected'),
            ),
          ),
        ),
      );
      final number = tester.getRect(find.text('14'));
      final star = find.byKey(const ValueKey('star'));
      final decoration = find.byKey(
        ValueKey(isToday ? 'today-frame' : 'selected'),
      );
      return {
        'content': star.evaluate().isEmpty
            ? number
            : number.expandToInclude(tester.getRect(star)),
        'decoration': tester.getRect(decoration),
      };
    }

    for (final (label, isToday) in [('selected', false), ('today', true)]) {
      for (final hasJournal in [false, true]) {
        testWidgets('$label${hasJournal ? ' with a journal star' : ''}', (
          tester,
        ) async {
          final rects = await pumpCell(
            tester,
            isToday: isToday,
            isSelected: !isToday,
            hasJournal: hasJournal,
          );
          final content = rects['content']!;
          final decoration = rects['decoration']!;

          expect(
            (decoration.center - content.center).distance,
            lessThanOrEqualTo(1),
            reason: 'centred on the number${hasJournal ? ' and star' : ''}',
          );
          expect(decoration.height, greaterThanOrEqualTo(content.height));
          expect(decoration.width, greaterThanOrEqualTo(content.width));
        });
      }
    }
  });
}
