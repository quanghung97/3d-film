import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_calendar_month/widgets/app_calendar_day_cell.dart';
import 'package:lifelight/common/widgets/keys/app_calendar_month_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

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

  testWidgets('keeps the journal star when today uses the selected style', (
    tester,
  ) async {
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
    expect(find.byKey(const ValueKey('today-frame')), findsNothing);
  });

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

  group('today background', () {
    final date = DateTime(2026, 10, 20);
    final todayKey = AppCalendarMonthKey.todayMarker(date);
    final selectedKey = AppCalendarMonthKey.selectedMarker(date);
    final numberKey = AppCalendarMonthKey.dayNumber(date);
    final dotKey = AppCalendarMonthKey.statusMarker(date);
    final starKey = AppCalendarMonthKey.journalMarker(date);

    Future<void> pumpToday(
      WidgetTester tester, {
      bool selected = false,
      bool journal = false,
      AstrologyTag? status,
    }) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          Center(
            child: AppCalendarDayCell(
              day: date.day,
              isCurrentMonth: true,
              isToday: true,
              isSelected: selected,
              hasJournal: journal,
              marker: _marker(status, dotKey),
              dayNumberKey: numberKey,
              todayMarkerKey: todayKey,
              journalSelectedItemKey: selectedKey,
              journalMarkerKey: starKey,
            ),
          ),
        ),
      );
    }

    testWidgets('uses stroke-color-3 instead of the ornate image', (
      tester,
    ) async {
      await pumpToday(tester);
      final marker = tester.widget<Positioned>(find.byKey(todayKey));
      expect(marker.child, isA<DecoratedBox>());
      final decoration =
          (marker.child as DecoratedBox).decoration as BoxDecoration;
      final colors = tester.element(find.byKey(numberKey)).appColors;
      expect(decoration.color, colors.stroke.strokeColor3);
      expect(decoration.color, const Color(0x33FFFFFF));
      expect(decoration.shape, BoxShape.circle);
    });

    testWidgets('keeps the selected gradient when today is selected', (
      tester,
    ) async {
      await pumpToday(tester, selected: true);
      expect(find.byKey(todayKey), findsNothing);
      final selected = tester.widget<Positioned>(find.byKey(selectedKey));
      expect(
        ((selected.child as DecoratedBox).decoration as BoxDecoration).gradient,
        AppGradients.subtleCardBorder,
      );
    });

    for (final selected in [false, true]) {
      testWidgets(
        '${selected ? 'selected' : 'today'} moves up without a dot or star',
        (tester) async {
          final backgroundKey = selected ? selectedKey : todayKey;
          await pumpToday(
            tester,
            selected: selected,
            status: AstrologyTag.supportive,
          );
          final withDot = tester.getRect(find.byKey(backgroundKey));
          final content = tester
              .getRect(find.byKey(numberKey))
              .expandToInclude(tester.getRect(find.byKey(dotKey)));
          expect(withDot.center.dy, closeTo(content.center.dy, 0.5));

          await pumpToday(tester, selected: selected);
          final withoutMarker = tester.getRect(find.byKey(backgroundKey));
          final number = tester.getRect(find.byKey(numberKey));
          expect(withoutMarker.center.dy, closeTo(number.center.dy, 0.5));
          expect(withoutMarker.top, lessThan(withDot.top));

          await pumpToday(tester, selected: selected, journal: true);
          final withStar = tester.getRect(find.byKey(backgroundKey));
          final journalContent = tester
              .getRect(find.byKey(numberKey))
              .expandToInclude(tester.getRect(find.byKey(starKey)));
          expect(withStar.center.dy, closeTo(journalContent.center.dy, 0.5));
          expect(withStar.height, greaterThan(withoutMarker.height));
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('status dot', () {
    final marker = AppCalendarMonthKey.statusMarker(DateTime(2026, 9, 14));
    const cellKey = ValueKey<String>('status-cell');

    Future<void> pumpCell(
      WidgetTester tester, {
      AstrologyTag? status,
      bool isCurrentMonth = true,
      bool isToday = false,
      bool isSelected = false,
      bool hasJournal = false,
      String? label,
    }) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          Center(
            child: AppCalendarDayCell(
              key: cellKey,
              day: 14,
              isCurrentMonth: isCurrentMonth,
              isToday: isToday,
              isSelected: isSelected,
              hasJournal: hasJournal,
              marker: _marker(status, marker, label: label),
            ),
          ),
        ),
      );
    }

    for (final (tag, color) in [
      (AstrologyTag.supportive, AppColors.calendarSupportive),
      (AstrologyTag.neutral, AppColors.calendarNeutral),
      (AstrologyTag.caution, AppColors.calendarCaution),
    ]) {
      testWidgets('${tag.name} is a 4pt circle 26pt below the cell top', (
        tester,
      ) async {
        await pumpCell(tester, status: tag);

        final dot = find.byKey(marker);
        expect(dot, findsOneWidget);
        final decoration =
            tester.widget<DecoratedBox>(dot).decoration as BoxDecoration;
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.color, color);
        final cell = tester.getRect(find.byKey(cellKey));
        final rect = tester.getRect(dot);
        expect(rect.size, const Size(4, 4));
        expect(rect.top - cell.top, 26);
        expect(rect.center.dx, closeTo(cell.center.dx, 0.01));
      });
    }

    testWidgets('draws nothing when the status is unknown', (tester) async {
      await pumpCell(tester);

      expect(find.byKey(marker), findsNothing);
    });

    testWidgets('draws nothing for an adjacent-month day', (tester) async {
      await pumpCell(
        tester,
        status: AstrologyTag.caution,
        isCurrentMonth: false,
      );

      expect(find.byKey(marker), findsNothing);
    });

    testWidgets('stays visible on the selected circle and today frame', (
      tester,
    ) async {
      await pumpCell(
        tester,
        status: AstrologyTag.supportive,
        isSelected: true,
        isToday: true,
      );

      final cell = tester.getRect(find.byKey(cellKey));
      final rect = tester.getRect(find.byKey(marker));
      expect(rect.top - cell.top, 26);
      expect(rect.size, const Size(4, 4));
    });

    testWidgets('exposes the caller-supplied semantic label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCell(
        tester,
        status: AstrologyTag.neutral,
        label: 'Neutral day',
      );

      expect(tester.getSemantics(find.byKey(marker)).label, 'Neutral day');
      handle.dispose();
    });
  });
}

Widget? _marker(AstrologyTag? status, Key markerKey, {String? label}) =>
    status == null
    ? null
    : Semantics(
        container: true,
        label: label,
        child: Center(
          child: SizedBox(
            width: 4,
            height: 4,
            child: DecoratedBox(
              key: markerKey,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (status) {
                  AstrologyTag.supportive => AppColors.calendarSupportive,
                  AstrologyTag.neutral => AppColors.calendarNeutral,
                  AstrologyTag.caution => AppColors.calendarCaution,
                },
              ),
            ),
          ),
        ),
      );
