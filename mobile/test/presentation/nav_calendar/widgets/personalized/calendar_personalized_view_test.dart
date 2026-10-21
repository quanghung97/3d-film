import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/calendar/models/responses/muhurta_response.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_time_window_display.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_personalized_view.dart';

import '../../../../visual/ui_evidence_capture.dart';

const _qualities = [
  ('HighlySuitable', 'very_lucky', 66.0),
  ('Suitable', 'lucky', 66.0),
  ('Mixed', 'neutral', 66.0),
  ('Caution', 'caution', 66.0),
  ('NotRecommended', 'bad_luck', 62.0),
];

MuhurtaResponse _response() => MuhurtaResponse.fromJson({
  'available': true,
  'windows': [
    for (var index = 0; index < _qualities.length; index++)
      {
        'startTime': '${index + 10}:05',
        'endTime': '${index + 10}:55',
        'quality': _qualities[index].$1,
        'infoTags': ['Named hour'],
        'supportiveReasons': ['Purpose-specific support'],
        'cautionReasons': ['Purpose-specific caution'],
      },
  ],
});

void main() {
  setUpAll(loadUiEvidenceFonts);

  for (final (locale, width, textScale) in [
    ('en', 390.0, 1.0),
    ('vi', 390.0, 1.0),
    ('vi', 320.0, 1.3),
    ('en', 768.0, 1.0),
  ]) {
    testWidgets('five distinct badges at $width in $locale text $textScale', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = Size(width * 2, 1172 * 2);
      addTearDown(tester.view.reset);
      final day = DateTime(2026, 10, 24);
      final windows = _response().toEntities(day);
      var asks = 0;
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.western,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: Scaffold(
              body: RepaintBoundary(
                key: CalendarKey.captureBoundary,
                child: CalendarPersonalizedView(
                  windows: windows,
                  onAskPriest: () => asks++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final labels = locale == 'en'
          ? [
              'Very lucky hour',
              'Lucky hour',
              'Neutral hour',
              'Caution hour',
              'Less suitable hour',
            ]
          : [
              'Giờ rất tốt',
              'Giờ tốt',
              'Giờ trung tính',
              'Giờ cần thận trọng',
              'Giờ chưa phù hợp',
            ];
      for (var index = 0; index < _qualities.length; index++) {
        final id = '${index + 10}:05-${index + 10}:55';
        final badgeFinder = find.byKey(CalendarKey.timeWindowBadge(id));
        expect(badgeFinder, findsOneWidget);
        final badge = tester.widget<Semantics>(badgeFinder);
        expect(badge.properties.label, labels[index]);
        expect(badge.properties.image, isTrue);
        final image = badge.child! as Image;
        expect(
          (image.image as AssetImage).assetName,
          'assets/images/calendar/image_calendar_${_qualities[index].$2}.webp',
        );
        final range = tester.widget<Text>(
          find.byKey(CalendarKey.timeWindowRange(id)),
        );
        expect(range.data, '${index + 10}:05 – ${index + 10}:55');
        expect(
          tester
              .widget<Text>(find.byKey(CalendarKey.timeWindowDescription(id)))
              .data,
          'Named hour\n+ Purpose-specific support\n- Purpose-specific caution',
        );
        final size = tester.getSize(badgeFinder);
        expect(
          size.width / size.height,
          closeTo(_qualities[index].$3 / 32, 1e-9),
        );
      }
      final l10n = AppLocalizations.of(
        tester.element(find.byKey(CalendarKey.personalizedView)),
      )!;
      expect(
        windows.askPriestQuote(day: day, l10n: l10n),
        [
          '24/10/2026',
          l10n.calendarPurposeFinance,
          l10n.calendarMuhurtaWindows,
          for (var index = 0; index < _qualities.length; index++)
            '${index + 10}:05 – ${index + 10}:55 · ${labels[index]}',
        ].join('\n'),
      );
      expect(tester.takeException(), isNull);

      await tester.runAsync(() async {
        final context = tester.element(find.byKey(CalendarKey.captureBoundary));
        for (final window in windows) {
          final badge = tester.widget<Semantics>(
            find.byKey(CalendarKey.timeWindowBadge(window.id)),
          );
          await precacheImage((badge.child! as Image).image, context);
        }
      });
      await tester.pump();
      final bounds = {
        for (final window in windows)
          window.polarity.name: (() {
            final rect = tester.getRect(
              find.byKey(CalendarKey.timeWindowBadge(window.id)),
            );
            return [rect.left, rect.top, rect.right, rect.bottom];
          })(),
      };
      await tester.runAsync(() async {
        await captureUiEvidence(
          tester,
          CalendarKey.captureBoundary,
          screen: 'calendar-muhurta-badges',
          state: 'five-tiers-text${textScale}x',
          locale: locale,
          theme: 'western',
        );
        if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
          final file = File(
            '../.ui-workspace/calendar-muhurta-badges/reports/'
            'badge-bounds--$locale--$width--text$textScale--'
            '${DateTime.now().microsecondsSinceEpoch}.json',
          )..parent.createSync(recursive: true);
          file.writeAsStringSync(
            jsonEncode({
              'logicalViewport': [width, 1172],
              'devicePixelRatio': 2,
              'locale': locale,
              'textScale': textScale,
              'badgeBounds': bounds,
            }),
          );
        }
      });
      await tester.ensureVisible(find.byKey(CalendarKey.askPriest));
      await tester.tap(find.byKey(CalendarKey.askPriest));
      await tester.pump();
      expect(asks, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }
}
