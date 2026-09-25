import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';

/// F-07b "Lunar Mansions Path" dasha timeline (Figma `461:9505`): plots
/// [SynastryDashaTimeline.points] across a 3-lane chart, rendered on
/// `AppDialogBg`.
void main() {
  testWidgets(
    'renders one marker per point, on the lane matching its tag, using the '
    'asset for that tag',
    (tester) async {
      await _pump(tester, _threeTagTimeline());

      final supportiveImage = tester.widget<Image>(
        find.byKey(SynastryKey.readingDashaMarker('2026-01-01')),
      );
      final neutralImage = tester.widget<Image>(
        find.byKey(SynastryKey.readingDashaMarker('2027-01-01')),
      );
      final cautionImage = tester.widget<Image>(
        find.byKey(SynastryKey.readingDashaMarker('2028-01-01')),
      );

      expect(
        (supportiveImage.image as AssetImage).assetName,
        contains('supportive'),
      );
      expect(
        (neutralImage.image as AssetImage).assetName,
        contains('neutral'),
      );
      expect(
        (cautionImage.image as AssetImage).assetName,
        contains('caution'),
      );

      final supportiveTop = tester
          .getTopLeft(find.byKey(SynastryKey.readingDashaMarker('2026-01-01')))
          .dy;
      final neutralTop = tester
          .getTopLeft(find.byKey(SynastryKey.readingDashaMarker('2027-01-01')))
          .dy;
      final cautionTop = tester
          .getTopLeft(find.byKey(SynastryKey.readingDashaMarker('2028-01-01')))
          .dy;

      expect(
        supportiveTop,
        lessThan(neutralTop),
        reason: 'supportive plots on the top lane, above neutral',
      );
      expect(
        neutralTop,
        lessThan(cautionTop),
        reason: 'neutral plots above caution, the bottom lane',
      );
    },
  );

  testWidgets('orders markers left-to-right by representative date', (
    tester,
  ) async {
    await _pump(tester, _threeTagTimeline());

    final firstLeft = tester
        .getTopLeft(find.byKey(SynastryKey.readingDashaMarker('2026-01-01')))
        .dx;
    final secondLeft = tester
        .getTopLeft(find.byKey(SynastryKey.readingDashaMarker('2027-01-01')))
        .dx;
    final thirdLeft = tester
        .getTopLeft(find.byKey(SynastryKey.readingDashaMarker('2028-01-01')))
        .dx;

    expect(firstLeft, lessThan(secondLeft));
    expect(secondLeft, lessThan(thirdLeft));
  });

  testWidgets('marks the anchor year active and leaves the others inactive', (
    tester,
  ) async {
    await _pump(tester, _threeTagTimeline());

    final activeTick = tester.widget<Text>(
      find.descendant(
        of: find.byKey(SynastryKey.readingDashaAxisTick(2027)),
        matching: find.byType(Text),
      ),
    );
    final inactiveTick = tester.widget<Text>(
      find.descendant(
        of: find.byKey(SynastryKey.readingDashaAxisTick(2025)),
        matching: find.byType(Text),
      ),
    );

    expect(activeTick.data, '2027');
    expect(inactiveTick.data, '2025');
    expect(
      activeTick.style!.color,
      isNot(inactiveTick.style!.color),
      reason: 'the anchor year is styled differently from the others',
    );
    expect(
      find.descendant(
        of: find.byKey(SynastryKey.readingDashaAxisTick(2027)),
        matching: find.byType(Container),
      ),
      findsOneWidget,
      reason: 'the active year shows the gold dot underneath it',
    );
    expect(
      find.descendant(
        of: find.byKey(SynastryKey.readingDashaAxisTick(2025)),
        matching: find.byType(Container),
      ),
      findsNothing,
      reason: 'inactive years have no dot',
    );
  });

  testWidgets('renders the three legend labels', (tester) async {
    await _pump(tester, _threeTagTimeline());

    final labels = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(SynastryKey.readingDashaTimelineLegend),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data)
        .toList();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(SynastryKey.readingDashaTimelineLegend)),
    )!;
    expect(labels, [
      l10n.synastryDashaTagSupportive,
      l10n.synastryDashaTagNeutral,
      l10n.synastryDashaTagCaution,
    ]);
  });

  testWidgets('renders the card shell with no markers for an empty timeline', (
    tester,
  ) async {
    await _pump(
      tester,
      const SynastryDashaTimeline(
        windowPreset: SynastryWindowPreset.threeYears,
        granularity: SynastryDashaGranularity.year,
        anchorDate: '2027-06-01',
        from: '2025-01-01',
        to: '2031-01-01',
        points: [],
      ),
    );

    expect(find.byKey(SynastryKey.readingDashaTimelineCanvas), findsOneWidget);
    expect(find.byKey(SynastryKey.readingDashaTimelineLegend), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'skips a point whose date is unparseable or falls outside the window, '
    'instead of throwing',
    (tester) async {
      await _pump(
        tester,
        SynastryDashaTimeline(
          windowPreset: SynastryWindowPreset.threeYears,
          granularity: SynastryDashaGranularity.year,
          anchorDate: '2027-06-01',
          from: '2025-01-01',
          to: '2028-01-01',
          points: [
            _point(date: 'not-a-date', tag: SynastryDashaTag.supportive),
            _point(date: '2020-01-01', tag: SynastryDashaTag.neutral),
            _point(date: '2035-01-01', tag: SynastryDashaTag.caution),
            _point(date: '2026-06-01', tag: SynastryDashaTag.supportive),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(SynastryKey.readingDashaMarker('not-a-date')),
        findsNothing,
      );
      expect(
        find.byKey(SynastryKey.readingDashaMarker('2020-01-01')),
        findsNothing,
        reason: 'before the window start',
      );
      expect(
        find.byKey(SynastryKey.readingDashaMarker('2035-01-01')),
        findsNothing,
        reason: 'after the window end',
      );
      expect(
        find.byKey(SynastryKey.readingDashaMarker('2026-06-01')),
        findsOneWidget,
      );
    },
  );

  testWidgets('does not divide by zero when from equals to', (tester) async {
    await _pump(
      tester,
      SynastryDashaTimeline(
        windowPreset: SynastryWindowPreset.oneYear,
        granularity: SynastryDashaGranularity.year,
        anchorDate: '2027-01-01',
        from: '2027-01-01',
        to: '2027-01-01',
        points: [
          _point(date: '2027-01-01', tag: SynastryDashaTag.supportive),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(SynastryKey.readingDashaMarker('2027-01-01')),
      findsOneWidget,
    );
  });

  testWidgets('thins year ticks across a long span instead of overflowing', (
    tester,
  ) async {
    await _pump(
      tester,
      SynastryDashaTimeline(
        windowPreset: SynastryWindowPreset.sevenYears,
        granularity: SynastryDashaGranularity.year,
        anchorDate: '2027-01-01',
        from: '2020-01-01',
        to: '2032-01-01',
        points: [
          _point(date: '2027-01-01', tag: SynastryDashaTag.supportive),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(SynastryKey.readingDashaAxisTick(2020)), findsOneWidget);
    expect(find.byKey(SynastryKey.readingDashaAxisTick(2032)), findsOneWidget);

    var renderedCount = 0;
    for (var year = 2020; year <= 2032; year++) {
      if (find.byKey(SynastryKey.readingDashaAxisTick(year)).evaluate().isNotEmpty) {
        renderedCount++;
      }
    }
    expect(
      renderedCount,
      lessThan(13),
      reason: 'a 13-year span must thin its ticks, not render all of them',
    );
  });

  testWidgets(
    'renders the card shell with no markers, indicator or ticks when '
    'from/to are unparseable, instead of throwing',
    (tester) async {
      await _pump(
        tester,
        SynastryDashaTimeline(
          windowPreset: SynastryWindowPreset.threeYears,
          granularity: SynastryDashaGranularity.year,
          anchorDate: '2027-06-01',
          from: 'not-a-date',
          to: 'also-not-a-date',
          points: [
            _point(date: '2027-01-01', tag: SynastryDashaTag.supportive),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(SynastryKey.readingDashaTimelineCard), findsOneWidget);
      expect(find.byKey(SynastryKey.readingDashaTimelineCanvas), findsOneWidget);
      expect(find.byKey(SynastryKey.readingDashaTimelineLegend), findsOneWidget);
      expect(
        find.byKey(SynastryKey.readingDashaMarker('2027-01-01')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'renders no active year tick when anchorDate is unparseable, instead of '
    'throwing',
    (tester) async {
      await _pump(
        tester,
        SynastryDashaTimeline(
          windowPreset: SynastryWindowPreset.threeYears,
          granularity: SynastryDashaGranularity.year,
          anchorDate: 'not-a-date',
          from: '2025-01-01',
          to: '2029-01-01',
          points: [
            _point(date: '2027-01-01', tag: SynastryDashaTag.supportive),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
      for (final year in [2025, 2026, 2027, 2028, 2029]) {
        expect(
          find.descendant(
            of: find.byKey(SynastryKey.readingDashaAxisTick(year)),
            matching: find.byType(Container),
          ),
          findsNothing,
          reason: 'no year can be active without a parseable anchorDate',
        );
      }
    },
  );

  testWidgets(
    'a marker exactly on the window start or end stays fully inside the '
    'canvas instead of overflowing it',
    (tester) async {
      await _pump(
        tester,
        SynastryDashaTimeline(
          windowPreset: SynastryWindowPreset.threeYears,
          granularity: SynastryDashaGranularity.year,
          anchorDate: '2027-01-01',
          from: '2025-01-01',
          to: '2029-01-01',
          points: [
            _point(date: '2025-01-01', tag: SynastryDashaTag.supportive),
            _point(date: '2029-01-01', tag: SynastryDashaTag.caution),
          ],
        ),
      );

      expect(tester.takeException(), isNull);

      final canvas = tester.getRect(
        find.byKey(SynastryKey.readingDashaTimelineCanvas),
      );
      final startMarker = tester.getRect(
        find.byKey(SynastryKey.readingDashaMarker('2025-01-01')),
      );
      final endMarker = tester.getRect(
        find.byKey(SynastryKey.readingDashaMarker('2029-01-01')),
      );

      expect(startMarker.left, greaterThanOrEqualTo(canvas.left));
      expect(endMarker.right, lessThanOrEqualTo(canvas.right));
    },
  );
}

SynastryDashaTimeline _threeTagTimeline() => SynastryDashaTimeline(
  windowPreset: SynastryWindowPreset.threeYears,
  granularity: SynastryDashaGranularity.year,
  anchorDate: '2027-06-01',
  from: '2025-01-01',
  to: '2029-01-01',
  points: [
    _point(date: '2026-01-01', tag: SynastryDashaTag.supportive),
    _point(date: '2027-01-01', tag: SynastryDashaTag.neutral),
    _point(date: '2028-01-01', tag: SynastryDashaTag.caution),
  ],
);

SynastryDashaPoint _point({
  required String date,
  required SynastryDashaTag tag,
}) => SynastryDashaPoint(
  startDate: date,
  endDate: date,
  representativeDate: date,
  mahaLordA: 'Jupiter',
  antarLordA: 'Venus',
  pratyantarLordA: 'Mercury',
  mahaLordB: 'Saturn',
  antarLordB: 'Mars',
  pratyantarLordB: 'Moon',
  tag: tag,
  score: 5,
  signals: const SynastryDashaSignals(
    relationship: 'friend',
    strength: 'moderate',
    varga: 'D9',
  ),
);

Future<void> _pump(
  WidgetTester tester,
  SynastryDashaTimeline timeline,
) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SynastryDashaTimelineCard(timeline: timeline),
        ),
      ),
    ),
  );
  await tester.pump();
}
