import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/chart_life_map_section.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

import '../../../../support/fake_lifemap_chart_repository.dart';

void main() {
  testWidgets('shows the ribbon and all twelve chart houses inline', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    expect(find.byKey(ChartKey.lifeMapBanner), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapTable), findsOneWidget);
    for (var house = 1; house <= 12; house++) {
      expect(find.byKey(ChartKey.lifeMapHouse(house)), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  group('while the chart loads', () {
    testWidgets('shows twelve placeholder rows under the ribbon, no spinner', (
      tester,
    ) async {
      final gate = Completer<void>();
      _viewport(tester);
      await tester.pumpWidget(
        _harness(
          chartRepository: FakeLifeMapChartRepository()
            ..pendingLoad = gate.future,
        ),
      );
      await tester.pump();

      expect(find.byKey(ChartKey.lifeMapBanner), findsOneWidget);
      expect(find.byKey(ChartKey.lifeMapTableSkeleton), findsOneWidget);
      for (var position = 1; position <= 12; position++) {
        expect(
          find.byKey(ChartKey.lifeMapSkeletonRow(position)),
          findsOneWidget,
        );
      }
      expect(find.byKey(ChartKey.lifeMapSkeletonRow(13)), findsNothing);
      expect(
        tester
            .widget<Column>(find.byKey(ChartKey.lifeMapTable))
            .children
            .map((child) => child.key),
        [ChartKey.lifeMapTableSkeleton],
        reason: 'the placeholder rows are all the table shows: no spinner',
      );
      expect(find.byKey(ChartKey.lifeMapHouse(1)), findsNothing);

      gate.complete();
      await tester.pump();
    });

    testWidgets('the rows replace the placeholders where they stood', (
      tester,
    ) async {
      final gate = Completer<void>();
      _viewport(tester);
      await tester.pumpWidget(
        _harness(
          chartRepository: FakeLifeMapChartRepository()
            ..pendingLoad = gate.future,
        ),
      );
      await tester.pump();
      final placeholders = [
        for (var position = 1; position <= 12; position++)
          tester.getRect(find.byKey(ChartKey.lifeMapSkeletonRow(position))),
      ];
      final loadingTable = tester.getRect(find.byKey(ChartKey.lifeMapTable));

      gate.complete();
      await tester.pump();

      expect(find.byKey(ChartKey.lifeMapTableSkeleton), findsNothing);
      for (var house = 1; house <= 12; house++) {
        expect(
          tester.getRect(find.byKey(ChartKey.lifeMapHouse(house))),
          placeholders[house - 1],
          reason: 'house $house lands exactly on its placeholder',
        );
      }
      expect(
        tester.getRect(find.byKey(ChartKey.lifeMapTable)),
        loadingTable,
        reason: 'the table keeps its height when the chart lands',
      );
    });
  });

  group('keeps the ribbon in every chart state', () {
    Future<void> expectRibbon(
      WidgetTester tester,
      FakeLifeMapChartRepository repository,
    ) async {
      _viewport(tester);
      await tester.pumpWidget(_harness(chartRepository: repository));
      await tester.pump();
      expect(find.byKey(ChartKey.lifeMapBanner), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(ChartKey.lifeMapBanner)).dy,
        lessThan(tester.getTopLeft(find.byKey(ChartKey.lifeMapTable)).dy),
      );
    }

    testWidgets('loading', (tester) async {
      final gate = Completer<void>();
      await expectRibbon(
        tester,
        FakeLifeMapChartRepository()..pendingLoad = gate.future,
      );
      expect(find.byKey(ChartKey.lifeMapTableSkeleton), findsOneWidget);
      gate.complete();
      await tester.pump();
    });

    testWidgets('failure', (tester) async {
      await expectRibbon(
        tester,
        FakeLifeMapChartRepository()
          ..failure = const AppFailure(AppFailureReason.network),
      );
      expect(find.byKey(ChartKey.lifeMapChartRetry), findsOneWidget);
    });

    testWidgets('empty', (tester) async {
      await expectRibbon(tester, FakeLifeMapChartRepository()..chart = null);
      expect(find.byKey(ChartKey.lifeMapChartStatusMessage), findsOneWidget);
    });

    testWidgets('loaded', (tester) async {
      await expectRibbon(tester, FakeLifeMapChartRepository());
      expect(find.byKey(ChartKey.lifeMapHouse(12)), findsOneWidget);
    });
  });

  testWidgets('loads the backend chart when the section mounts', (
    tester,
  ) async {
    final repository = FakeLifeMapChartRepository();
    _viewport(tester);
    await tester.pumpWidget(_harness(chartRepository: repository));
    await tester.pump();

    expect(repository.loadCallCount, 1);
    final themes = find.byKey(ChartKey.lifeMapHouseThemes(1));
    expect(tester.widget<Text>(themes).data, 'Meaning 1');
    expect(
      tester.widget<Text>(themes).style!.color,
      AppTheme.western.extension<AppColors>()!.text.base.whiteSecondary,
      reason: 'Figma sets the house themes in tx-base-white secondary',
    );
  });

  testWidgets('localizes a Western chart sign instead of using enum names', (
    tester,
  ) async {
    final repository = FakeLifeMapChartRepository(
      chart: const WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 1,
            sign: ZodiacSign.leo,
            meaning: 'Self',
          ),
        ],
      ),
    );
    _viewport(tester);
    await tester.pumpWidget(_harness(chartRepository: repository));
    await tester.pump();

    final name = find.byKey(ChartKey.lifeMapHouseName(1));
    expect(tester.widget<Text>(name).data, 'Leo');
  });

  testWidgets('localizes the ribbon in Vietnamese', (tester) async {
    final handle = tester.ensureSemantics();
    _viewport(tester);
    await tester.pumpWidget(_harness(locale: const Locale('vi')));
    await tester.pump();

    final banner = find.byKey(ChartKey.lifeMapBanner);
    expect(tester.getSemantics(banner).label, 'Bản đồ cuộc đời');
    handle.dispose();
  });

  testWidgets('large text on a narrow screen keeps every house readable', (
    tester,
  ) async {
    _viewport(tester, size: const Size(320, 600));
    await tester.pumpWidget(_harness(textScaler: const TextScaler.linear(1.5)));
    await tester.pump();

    expect(find.byKey(ChartKey.lifeMapHouseName(1)), findsOneWidget);
    expect(find.byKey(ChartKey.lifeMapHouseThemes(12)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness({
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
  ILifeMapChartRepository? chartRepository,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      // The Chart tab scrolls the section; this harness stands in for it.
      child: Scaffold(
        body: SingleChildScrollView(
          child: ChartLifeMapSection(
            createChartBloc: () => LifeMapChartBloc(
              chartRepository ?? FakeLifeMapChartRepository(),
            ),
          ),
        ),
      ),
    ),
  ),
);

void _viewport(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
