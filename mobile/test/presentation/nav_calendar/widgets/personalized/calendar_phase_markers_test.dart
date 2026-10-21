import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_status_display.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_phase_markers.dart';

import '../../../../support/calendar_phase_fixtures.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final count in [1, 2, 3]) {
      testWidgets(
        '$count phases keep server order and accessible times in $direction',
        (tester) async {
          tester.view
            ..physicalSize = const Size(390, 844)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final semantics = tester.ensureSemantics();

          final source = calendarMultiPhaseFixture(DateTime(2026, 10, 24));
          final summary = CalendarDaySummary(
            date: source.date,
            dayTags: source.dayTags.take(count).toList(),
            personalPeriods: source.personalPeriods,
          );
          await tester.pumpWidget(
            ScreenUtilPlusInit(
              designSize: const Size(390, 844),
              builder: (_, _) => MaterialApp(
                theme: AppTheme.western,
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: Directionality(
                    textDirection: direction,
                    child: CalendarPhaseMarkers(summary: summary),
                  ),
                ),
              ),
            ),
          );
          double? previousX;
          for (final phase in summary.dayTags) {
            final marker = find.byKey(
              CalendarKey.phaseMarker(summary.date, phase.startAt),
            );
            expect(marker, findsOneWidget);
            final rect = tester.getRect(marker);
            expect(rect.size, const Size(4, 4));
            if (previousX != null) expect(rect.left, greaterThan(previousX));
            previousX = rect.left;
            final label = tester.getSemantics(marker).label;
            expect(label, contains(phase.startTime));
            expect(label, contains(phase.endTime));
            final widget = tester.widget<Semantics>(marker);
            final dot = (widget.child! as SizedBox).child! as DecoratedBox;
            expect(
              (dot.decoration as BoxDecoration).color,
              phase.tag.calendarColor,
            );
          }
          for (final phase in source.dayTags.skip(count)) {
            expect(
              find.byKey(CalendarKey.phaseMarker(summary.date, phase.startAt)),
              findsNothing,
            );
          }
          expect(tester.takeException(), isNull);
          semantics.dispose();
        },
      );
    }
  }
}
