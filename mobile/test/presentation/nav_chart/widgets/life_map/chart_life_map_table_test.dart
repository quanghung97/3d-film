import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/chart_life_map_table.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

void main() {
  for (final chart in <PartnerChartResult>[
    const VedicPartnerChartResult(
      houses: [
        VedicPartnerChartHouse(
          house: 9,
          sign: ZodiacSign.leo,
          meaning: 'Selected original house',
          planets: [VedicPartnerChartPlanet(planet: AstrologyPlanet.uranus)],
        ),
        VedicPartnerChartHouse(house: 2, planets: []),
      ],
    ),
    const WesternPartnerChartResult(
      houses: [
        WesternPartnerChartHouse(
          house: 9,
          sign: ZodiacSign.leo,
          meaning: 'Selected original house',
          planets: [WesternPartnerChartPlanet(planet: AstrologyPlanet.pluto)],
        ),
        WesternPartnerChartHouse(house: 2, planets: []),
      ],
    ),
  ]) {
    testWidgets(
      '${chart.mode.name} full row selects original house immediately',
      (tester) async {
        _viewport(tester);
        final semantics = tester.ensureSemantics();
        final selected = <LifeMapHouseDetail>[];
        await tester.pumpWidget(
          _harness(
            state: LifeMapChartState(
              status: AppBlocStatus.success,
              chart: chart,
            ),
            onSelected: selected.add,
          ),
        );
        final glyph = tester.widget<SvgPicture>(
          find.byKey(ChartKey.lifeMapHouseZodiac(9)),
        );
        expect(
          (glyph.bytesLoader as SvgAssetLoader).assetName,
          'assets/icons/zodiac/lifemap/leo.svg',
        );
        final row = find.byKey(ChartKey.lifeMapHouse(9));
        expect(row, findsOneWidget);
        expect(tester.getSemantics(row).flagsCollection.isButton, isTrue);
        expect(
          tester
              .getSemantics(row)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );
        final rect = tester.getRect(row);
        var taps = 0;
        for (final point in [
          rect.topLeft + const Offset(1, 1),
          rect.topRight + const Offset(-1, 1),
          rect.bottomLeft + const Offset(1, -1),
          rect.bottomRight + const Offset(-1, -1),
        ]) {
          await tester.tapAt(point);
          expect(selected, hasLength(++taps));
        }
        expect(selected, hasLength(4));
        final detail = selected.first;
        expect(detail.mode, chart.mode);
        expect(detail.number, 9);
        expect(detail.sign, ZodiacSign.leo);
        expect(detail.meaning, 'Selected original house');
        expect(
          detail.planets!.single.planet,
          chart.mode == AstrologyMode.vedic
              ? AstrologyPlanet.uranus
              : AstrologyPlanet.pluto,
        );
        expect(tester.takeException(), isNull);
        semantics.dispose();
      },
    );
  }

  testWidgets(
    'legacy table without callback keeps loaded rows noninteractive',
    (tester) async {
      _viewport(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _harness(
          state: const LifeMapChartState(
            status: AppBlocStatus.success,
            chart: VedicPartnerChartResult(
              houses: [VedicPartnerChartHouse(house: 1)],
            ),
          ),
        ),
      );
      final row = find.byKey(ChartKey.lifeMapHouse(1));
      expect(tester.getSemantics(row).flagsCollection.isButton, isFalse);
      expect(
        tester
            .getSemantics(row)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets('loading and refresh placeholders never select a house', (
    tester,
  ) async {
    _viewport(tester);
    final semantics = tester.ensureSemantics();
    final selected = <LifeMapHouseDetail>[];
    for (final status in [AppBlocStatus.loading, AppBlocStatus.refreshing]) {
      await tester.pumpWidget(
        _harness(
          state: LifeMapChartState(
            status: status,
            chart: const VedicPartnerChartResult(
              houses: [VedicPartnerChartHouse(house: 1)],
            ),
          ),
          onSelected: selected.add,
        ),
      );
      final row = find.byKey(ChartKey.lifeMapSkeletonRow(1));
      expect(row, findsOneWidget);
      expect(find.byKey(ChartKey.lifeMapHouse(1)), findsNothing);
      expect(
        tester
            .getSemantics(row)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
      await tester.tap(row, warnIfMissed: false);
      expect(selected, isEmpty);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    semantics.dispose();
  });

  testWidgets('missing numbers cannot collide with a real numbered row', (
    tester,
  ) async {
    _viewport(tester);
    final selected = <LifeMapHouseDetail>[];
    await tester.pumpWidget(
      _harness(
        state: const LifeMapChartState(
          status: AppBlocStatus.success,
          chart: VedicPartnerChartResult(
            houses: [
              VedicPartnerChartHouse(house: 1, meaning: 'Real first house'),
              VedicPartnerChartHouse(meaning: 'Missing number'),
            ],
          ),
        ),
        onSelected: selected.add,
      ),
    );
    expect(find.byKey(ChartKey.lifeMapHouse(1)), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapHouseThemes(1)), findsOneWidget);
    final missing = find.byKey(ChartKey.lifeMapHouse(null, sourceIndex: 1));
    expect(missing, findsOneWidget);
    await tester.tap(missing);
    expect(selected.single.number, isNull);
    expect(selected.single.meaning, 'Missing number');
    await tester.tap(find.byKey(ChartKey.lifeMapHouse(1)));
    expect(selected.last.number, 1);
    expect(selected.last.meaning, 'Real first house');
    expect(tester.takeException(), isNull);
  });

  testWidgets('duplicate numbers select separate original source houses', (
    tester,
  ) async {
    _viewport(tester);
    final selected = <LifeMapHouseDetail>[];
    await tester.pumpWidget(
      _harness(
        state: const LifeMapChartState(
          status: AppBlocStatus.success,
          chart: WesternPartnerChartResult(
            houses: [
              WesternPartnerChartHouse(
                house: 8,
                meaning: 'First source',
                planets: [],
              ),
              WesternPartnerChartHouse(house: 8, meaning: 'Second source'),
            ],
          ),
        ),
        onSelected: selected.add,
      ),
    );
    for (var source = 0; source < 2; source++) {
      final row = find.byKey(ChartKey.lifeMapHouse(8, sourceIndex: source));
      expect(row, findsOneWidget);
      expect(
        find.byKey(ChartKey.lifeMapHouseThemes(8, sourceIndex: source)),
        findsOneWidget,
      );
      await tester.tap(row);
    }
    expect(selected.map((detail) => detail.meaning), [
      'First source',
      'Second source',
    ]);
    expect(selected.first.planets, isEmpty);
    expect(selected.last.planets, isNull);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness({
  required LifeMapChartState state,
  ValueChanged<LifeMapHouseDetail>? onSelected,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ChartLifeMapTable(
        chartState: state,
        onRetry: () {},
        onHouseSelected: onSelected,
      ),
    ),
  ),
);

void _viewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
