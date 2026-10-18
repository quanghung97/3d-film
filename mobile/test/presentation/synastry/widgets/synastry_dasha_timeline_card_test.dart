import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/curved_ribbon_caption.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';

/// F-07b "Lunar Mansions Path" dasha timeline (Figma `461:9505`): plots
/// [SynastryDashaTimeline.points] across a 3-lane chart, rendered on
/// `AppDialogBg` in its dark Synastry variant (Figma `2174:29917`).
void main() {
  testWidgets('is framed by AppDialogBg in its dark Synastry variant', (
    tester,
  ) async {
    await _pump(tester, _threeTagTimeline());

    // Figma `2174:29917`: the `#363636 -> #161616` fill inside the same
    // `#D2BFA1` notched border, replacing the light parchment frame.
    expect(
      tester.widget<AppDialogBg>(find.byType(AppDialogBg)).isDarkSynastry,
      isTrue,
    );
  });

  testWidgets(
    'renders one marker per year/tag group, on the lane matching its tag, using the '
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
      expect((neutralImage.image as AssetImage).assetName, contains('neutral'));
      expect((cautionImage.image as AssetImage).assetName, contains('caution'));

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
    // Figma `2174:29951`/`2174:29945`: on the dark card the anchor year is
    // full `tx-base-white` and the rest are the same white at 30%.
    final colors = AppTheme.western.extension<AppColors>()!;
    expect(activeTick.style!.color, colors.text.base.white);
    expect(inactiveTick.style!.color, colors.text.base.whiteFaint);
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
        points: [_point(date: '2027-01-01', tag: SynastryDashaTag.supportive)],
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
        points: [_point(date: '2027-01-01', tag: SynastryDashaTag.supportive)],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(SynastryKey.readingDashaAxisTick(2020)), findsOneWidget);
    expect(find.byKey(SynastryKey.readingDashaAxisTick(2032)), findsOneWidget);

    var renderedCount = 0;
    for (var year = 2020; year <= 2032; year++) {
      if (find
          .byKey(SynastryKey.readingDashaAxisTick(year))
          .evaluate()
          .isNotEmpty) {
        renderedCount++;
      }
    }
    expect(
      renderedCount,
      lessThan(13),
      reason: 'a 13-year span must thin its ticks, not render all of them',
    );
  });

  testWidgets('renders the card shell with no markers, indicator or ticks when '
      'from/to are unparseable, instead of throwing', (tester) async {
    await _pump(
      tester,
      SynastryDashaTimeline(
        windowPreset: SynastryWindowPreset.threeYears,
        granularity: SynastryDashaGranularity.year,
        anchorDate: '2027-06-01',
        from: 'not-a-date',
        to: 'also-not-a-date',
        points: [_point(date: '2027-01-01', tag: SynastryDashaTag.supportive)],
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
  });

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
    'every marker lands on its own year tick\'s centre, not a continuous '
    'date fraction',
    (tester) async {
      // Measured off Figma `461:9427`: the twelve markers sit at canvas-
      // relative x 23, 73, 117, 163, 209, 256, 302 — the same seven values as
      // the year tick centres (24.0, 70.7, 116.8, 163.0, 209.7, 256.8, 303.0),
      // within hand-placement noise. Periods are plotted per year, like the
      // "now" indicator, not at an exact instant within the window.
      await _pump(tester, _threeTagTimeline());

      for (final (date, year) in const [
        ('2026-01-01', 2026),
        ('2027-01-01', 2027),
        ('2028-01-01', 2028),
      ]) {
        expect(
          tester.getCenter(find.byKey(SynastryKey.readingDashaMarker(date))).dx,
          closeTo(
            tester
                .getCenter(find.byKey(SynastryKey.readingDashaAxisTick(year)))
                .dx,
            1.0,
          ),
          reason: 'the $year marker must sit on the $year tick',
        );
      }
    },
  );

  testWidgets(
    'the "now" indicator lands exactly on the active year tick\'s centre, '
    'not a continuous date fraction',
    (tester) async {
      await _pump(tester, _threeTagTimeline());

      final indicatorX = _indicatorX(tester);
      final canvasLeft = tester
          .getRect(find.byKey(SynastryKey.readingDashaTimelineCanvas))
          .left;
      final activeTickCenterX = tester
          .getCenter(find.byKey(SynastryKey.readingDashaAxisTick(2027)))
          .dx;

      expect(indicatorX, isNotNull);
      expect(
        canvasLeft + indicatorX!,
        closeTo(activeTickCenterX, 1.0),
        reason:
            'the indicator and the active year tick must share the same '
            'coordinate system instead of drifting apart',
      );
    },
  );

  testWidgets(
    'the "now" indicator still lands on the active tick\'s centre after '
    'year-tick thinning',
    (tester) async {
      await _pump(
        tester,
        SynastryDashaTimeline(
          windowPreset: SynastryWindowPreset.sevenYears,
          granularity: SynastryDashaGranularity.year,
          anchorDate: '2026-01-01',
          from: '2020-01-01',
          to: '2032-01-01',
          points: [
            _point(date: '2026-01-01', tag: SynastryDashaTag.supportive),
          ],
        ),
      );

      // Same thinned 7-tick window as the "thins year ticks" test above;
      // 2026 is one of the surviving ticks after thinning.
      expect(
        find.byKey(SynastryKey.readingDashaAxisTick(2026)),
        findsOneWidget,
      );

      final indicatorX = _indicatorX(tester);
      final canvasLeft = tester
          .getRect(find.byKey(SynastryKey.readingDashaTimelineCanvas))
          .left;
      final activeTickCenterX = tester
          .getCenter(find.byKey(SynastryKey.readingDashaAxisTick(2026)))
          .dx;

      expect(indicatorX, isNotNull);
      expect(
        canvasLeft + indicatorX!,
        closeTo(activeTickCenterX, 1.0),
        reason:
            'thinning must not break the shared coordinate system between '
            'the indicator and the active tick',
      );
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

  testWidgets('tapping a type marker opens its detail sheet', (tester) async {
    final timeline = SynastryDashaTimeline(
      windowPreset: SynastryWindowPreset.threeYears,
      granularity: SynastryDashaGranularity.year,
      anchorDate: '2027-01-01',
      from: '2026-01-01',
      to: '2028-01-01',
      points: [
        _point(
          date: '2027-01-01',
          tag: SynastryDashaTag.supportive,
          eventDensity: 4,
          events: const [
            SynastryDashaEvent(
              kind: SynastryDashaEventKind.ingress,
              planet: 'Jupiter',
              occursAtUtc: '2027-01-02T00:00:00Z',
              detail: 'A period of deeper connection',
            ),
            SynastryDashaEvent(
              kind: SynastryDashaEventKind.aspect,
              planet: 'Venus',
              occursAtUtc: '2027-01-03T00:00:00Z',
              detail: 'Shared growth & understanding',
            ),
          ],
        ),
      ],
    );

    await _pump(tester, timeline);

    await tester.tap(find.byKey(SynastryKey.readingDashaMarker('2027-01-01')));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.readingDashaDetailSheet), findsOneWidget);
    expect(find.byKey(SynastryKey.readingDashaSheetTitle), findsOneWidget);
    expect(find.byType(CurvedRibbonCaption), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(
              SynastryKey.readingDashaSheetCategory(
                SynastryDashaTag.supportive.name,
              ),
            ),
          )
          .data,
      'Favorable (1 event)',
    );
    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2027-01-01')),
      findsOneWidget,
    );
    expect(
      find.text(
        'A: Major: Jupiter - Sub: Venus - Sub-sub: Mercury\n'
        'B: Major: Saturn - Sub: Mars - Sub-sub: Moon',
      ),
      findsOneWidget,
    );
    expect(find.text('A period of deeper connection'), findsOneWidget);
    expect(find.text('Shared growth & understanding'), findsOneWidget);
  });

  testWidgets(
    'tapping a tag marker opens every period with that tag in the year',
    (tester) async {
      await _pump(
        tester,
        SynastryDashaTimeline(
          windowPreset: SynastryWindowPreset.threeYears,
          granularity: SynastryDashaGranularity.year,
          anchorDate: '2027-01-01',
          from: '2026-01-01',
          to: '2028-01-01',
          points: [
            _point(date: '2027-01-01', tag: SynastryDashaTag.neutral),
            _point(date: '2027-06-01', tag: SynastryDashaTag.neutral),
            _point(date: '2027-09-01', tag: SynastryDashaTag.caution),
          ],
        ),
      );

      expect(
        find.byKey(SynastryKey.readingDashaMarker('2027-01-01')),
        findsOneWidget,
      );
      expect(
        find.byKey(SynastryKey.readingDashaMarker('2027-06-01')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(SynastryKey.readingDashaMarker('2027-01-01')),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(
              find.byKey(
                SynastryKey.readingDashaSheetCategory(
                  SynastryDashaTag.neutral.name,
                ),
              ),
            )
            .data,
        'Neutral (2 events)',
      );
      expect(
        find.byKey(SynastryKey.readingDashaSheetPoint('2027-01-01')),
        findsOneWidget,
      );
      expect(
        find.byKey(SynastryKey.readingDashaSheetPoint('2027-06-01')),
        findsOneWidget,
      );
      expect(
        find.byKey(SynastryKey.readingDashaSheetPoint('2027-09-01')),
        findsNothing,
      );
    },
  );

  testWidgets('tapping a year opens every period in that year', (tester) async {
    await _pump(
      tester,
      SynastryDashaTimeline(
        windowPreset: SynastryWindowPreset.threeYears,
        granularity: SynastryDashaGranularity.year,
        anchorDate: '2027-01-01',
        from: '2026-01-01',
        to: '2028-01-01',
        points: [
          _point(
            date: '2026-01-01',
            tag: SynastryDashaTag.supportive,
            eventDensity: 3,
          ),
          _point(
            date: '2026-06-01',
            tag: SynastryDashaTag.supportive,
            eventDensity: 5,
          ),
          _point(
            date: '2027-01-01',
            tag: SynastryDashaTag.caution,
            eventDensity: 7,
          ),
        ],
      ),
    );

    await tester.tap(find.byKey(SynastryKey.readingDashaAxisTick(2026)));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.readingDashaDetailSheet), findsOneWidget);
    expect(find.byType(CurvedRibbonCaption), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(
              SynastryKey.readingDashaSheetCategory(
                SynastryDashaTag.supportive.name,
              ),
            ),
          )
          .data,
      'Favorable (2 events)',
    );
    expect(
      find.byKey(
        SynastryKey.readingDashaSheetConnector(
          SynastryDashaTag.supportive.name,
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2026-01-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2026-06-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2027-01-01')),
      findsNothing,
    );
  });

  testWidgets('counts rendered period items without the ICU placeholder', (
    tester,
  ) async {
    await _pump(
      tester,
      SynastryDashaTimeline(
        windowPreset: SynastryWindowPreset.threeYears,
        granularity: SynastryDashaGranularity.year,
        anchorDate: '2027-01-01',
        from: '2027-01-01',
        to: '2027-01-01',
        points: [
          _point(
            date: '2027-01-01',
            tag: SynastryDashaTag.supportive,
            eventDensity: 7,
          ),
        ],
      ),
      locale: const Locale('vi'),
    );

    await tester.tap(find.byKey(SynastryKey.readingDashaMarker('2027-01-01')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.byKey(
              SynastryKey.readingDashaSheetCategory(
                SynastryDashaTag.supportive.name,
              ),
            ),
          )
          .data,
      'Thuận lợi (1 sự kiện)',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(SynastryKey.readingDashaSheetLords('2027-01-01')),
          )
          .textSpan!
          .toPlainText(),
      'A: Đại vận: Sao Mộc - Tiểu vận: Sao Kim - Tiểu tiểu vận: Sao Thủy\n'
      'B: Đại vận: Sao Thổ - Tiểu vận: Sao Hỏa - Tiểu tiểu vận: Mặt Trăng',
    );
  });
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
  int? eventDensity,
  List<SynastryDashaEvent>? events,
}) => SynastryDashaPoint(
  startDate: date,
  endDate: date,
  representativeDate: date,
  mahaLordA: AstrologyPlanet.jupiter,
  antarLordA: AstrologyPlanet.venus,
  pratyantarLordA: AstrologyPlanet.mercury,
  mahaLordB: AstrologyPlanet.saturn,
  antarLordB: AstrologyPlanet.mars,
  pratyantarLordB: AstrologyPlanet.moon,
  tag: tag,
  score: 5,
  signals: SynastryDashaSignals(
    relationship: 'friend',
    strength: 'moderate',
    varga: 'D9',
    eventDensity: eventDensity,
  ),
  events: events,
);

/// The "now" indicator is painted by `_DashaChartPainter`, a private class
/// this test file cannot import a type from, so its canvas-relative
/// `indicatorX` field is read dynamically off the mounted `CustomPaint`
/// instead of via a widget key.
double? _indicatorX(WidgetTester tester) {
  final customPaint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byKey(SynastryKey.readingDashaTimelineCanvas),
      matching: find.byType(CustomPaint),
    ),
  );
  return (customPaint.painter as dynamic).indicatorX as double?;
}

Future<void> _pump(
  WidgetTester tester,
  SynastryDashaTimeline timeline, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SynastryDashaTimelineCard(timeline: timeline)),
      ),
    ),
  );
  await tester.pump();
}
