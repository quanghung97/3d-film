import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/gen/assets.gen.dart';

import '../test/visual/life_cycles_capture_app.dart';
import '../test/support/chart_life_period_fixtures.dart';
import '../test/support/fake_lifemap_chart_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'browse real Chart UI with controlled cycle and placement fixtures',
    (tester) async {
      await tester.pumpWidget(const LifeCyclesCaptureApp());
      await tester.pumpAndSettle();
      final context = tester.element(find.byKey(ChartKey.cyclesSection));
      await tester.runAsync(
        () => Future.wait([
          for (final asset in Assets.images.transitOrbit.values)
            precacheImage(asset.provider(), context),
          precacheImage(
            Assets.images.conversationComposeEmpty.provider(),
            context,
          ),
        ]),
      );
      await tester.pumpAndSettle();
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(RegExp('[^0-9]'), '')
          .substring(0, 14);
      Future<void> capture(String screen, String state) async {
        await binding.takeScreenshot(
          '$screen--$state--iphone-14-pro-max--vi--western--$timestamp',
        );
      }

      expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
      expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
      expect(find.byKey(ChartKey.cyclePriestArt), findsOneWidget);
      expect(
        tester.getSize(find.byKey(ChartKey.cyclePriestArt)).width,
        closeTo(160.w, 0.5),
      );
      expect(
        tester.widget<Icon>(find.byKey(ChartKey.cyclePriestChevron)).size,
        closeTo(22.r, 0.5),
      );
      expect(
        tester.getSize(find.byKey(ChartKey.cyclePriestArt)).height,
        greaterThanOrEqualTo(
          tester.getSize(find.byKey(ChartKey.cyclePriestCrop)).height * 2.5,
        ),
      );
      expect(
        tester.getTopLeft(find.byKey(ChartKey.cyclePriestTitle)).dx,
        closeTo(
          tester.getTopLeft(find.byKey(ChartKey.cyclePriestCrop)).dx,
          0.5,
        ),
      );
      expect(
        tester.getCenter(find.byKey(ChartKey.cycleTab('maha'))).dx,
        lessThan(tester.getCenter(find.byKey(ChartKey.cycleTab('antar'))).dx),
      );
      expect(
        tester.getCenter(find.byKey(ChartKey.cycleTab('antar'))).dx,
        lessThan(tester.getCenter(find.byKey(ChartKey.cycleTab('praty'))).dx),
      );
      final minorTitle = tester
          .widget<Text>(find.byKey(ChartKey.cycleSummaryTitle))
          .data;
      await capture('chart-life-cycles', 'minor-current');
      await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
      await capture('chart-life-cycles', 'sub-period-current');
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleProgress), findsOneWidget);
      final rail = tester.getRect(find.byKey(ChartKey.cyclesConnector));
      expect(rail.height, greaterThanOrEqualTo(68));
      final timeline = tester.getRect(find.byKey(ChartKey.cyclesTimeline));
      expect(rail.top, greaterThanOrEqualTo(timeline.top));
      expect(rail.bottom, lessThanOrEqualTo(timeline.bottom));
      await capture('chart-life-cycles', 'major-current');
      await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(ChartKey.cycleSummaryTitle)).data,
        minorTitle,
      );

      await tester.tap(find.byKey(ChartKey.lifeMapAction));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.lifeMapHouse(1)), findsOneWidget);
      await capture('life-map', 'twelve-houses');
      await tester.drag(
        find.byKey(ChartKey.lifeMapScroll),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      final houseTop = tester
          .getTopLeft(find.byKey(ChartKey.lifeMapHouse(1)))
          .dy;
      await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.lifeMapPlanet('rahu')), findsOneWidget);
      await capture('life-map', 'nine-planets');
      await tester.tap(find.byKey(ChartKey.lifeMapHousesTab));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy,
        closeTo(houseTop, 0.5),
      );
      await tester.tap(find.byKey(AppBarWrapperKey.backButton));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      final gate = Completer<void>();
      final repository =
          FakeLifeMapChartRepository(
              chart: VedicPartnerChartResult(lifePeriods: sampleLifePeriods()),
            )
            ..pendingMinorLoad = gate.future
            ..minorFailure = const AppFailure(AppFailureReason.network);
      await tester.pumpWidget(LifeCyclesCaptureApp(repository: repository));
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byKey(ChartKey.cyclesLoading), findsOneWidget);
      expect(find.byKey(ChartKey.cycleSkeletonTimeline), findsOneWidget);
      expect(find.byKey(ChartKey.cycleSkeletonSummary), findsOneWidget);
      expect(
        tester.getSize(find.byKey(ChartKey.cycleSkeletonArt)),
        Size.square(68.r),
      );
      await capture('chart-life-cycles', 'minor-loading');
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cyclesRetry), findsOneWidget);
      await capture('chart-life-cycles', 'minor-failure');
      repository
        ..pendingMinorLoad = null
        ..minorFailure = null
        ..minorPeriods = manyLifePeriods(9);
      await tester.tap(find.byKey(ChartKey.cyclesRetry));
      await tester.pumpAndSettle();
      expect(repository.minorRequests, hasLength(2));
      expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
