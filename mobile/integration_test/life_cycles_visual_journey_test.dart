import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

import '../test/visual/life_cycles_capture_app.dart';
import '../test/support/chart_life_period_fixtures.dart';
import '../test/support/fake_lifemap_chart_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('browse cycles with swipe tap arrows and minor retry', (
    tester,
  ) async {
    await tester.pumpWidget(const LifeCyclesCaptureApp());
    await tester.pumpAndSettle();
    final context = tester.element(find.byKey(ChartKey.cyclesSection));
    await tester.runAsync(
      () => Future.wait([
        for (final asset in Assets.images.transitOrbit.values)
          precacheImage(asset.provider(), context),
        precacheImage(
          Assets.images.lifeCycles.centerHaloBackground.provider(),
          context,
        ),
        precacheImage(
          Assets.images.lifeCycles.centerHaloGlow.provider(),
          context,
        ),
        precacheImage(Assets.images.lifeCycles.sideHalo.provider(), context),
      ]),
    );
    await tester.pumpAndSettle();
    String text(Key key) => tester.widget<Text>(find.byKey(key)).data!;
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(RegExp('[^0-9]'), '')
        .substring(0, 14);
    Future<void> capture(String state) async {
      await binding.takeScreenshot(
        'chart-life-cycles--$state--iphone-14-pro-max--vi--western--$timestamp',
      );
    }

    await capture('text-motion-before-swipe');
    final initialYears = text(ChartKey.cycleSummaryYears);
    expect(text(ChartKey.cycleSummaryTitle), isNotEmpty);
    expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsOneWidget);
    expect(
      tester
          .widget<LifelightMarkdown>(find.byKey(ChartKey.cycleMeaningMarkdown))
          .data,
      contains('**Định hướng của chu kỳ**'),
    );
    expect(
      tester.getBottomLeft(find.byKey(ChartKey.cycleMeaning)).dy,
      lessThan(tester.getTopLeft(find.byKey(ChartKey.cycleAskPriest)).dy),
    );
    final labelStart = tester.getTopLeft(
      find.byKey(ChartKey.cycleSummaryTitle),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
    );
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-45, 0));
    await tester.pump();
    expect(
      tester.getTopLeft(find.byKey(ChartKey.cycleSummaryTitle)).dx,
      lessThan(labelStart.dx),
    );
    await tester.pumpAndSettle();
    await capture('text-motion-mid-swipe');
    await gesture.moveBy(const Offset(-125, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(text(ChartKey.cycleSummaryYears), isNot(initialYears));
    expect(text(ChartKey.cycleMeaningText), contains('Một giai đoạn'));
    expect(find.byKey(ChartKey.cycleMeaningMarkdown), findsNothing);
    await capture('text-motion-after-swipe');
    await tester.tap(find.byKey(ChartKey.cyclePrevious));
    await tester.pumpAndSettle();
    expect(text(ChartKey.cycleSummaryYears), initialYears);
    for (var step = 0; step < 4; step++) {
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
    }
    const saturnId = 'saturn-2070-01-01-2080-01-01';
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(saturnId))).width,
      closeTo(80.r, .001),
    );
    await capture('saturn-corner-soft-halo');
    await tester.tap(find.byKey(ChartKey.cycleNext));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(saturnId))).width,
      closeTo(120.r, .001),
    );
    await capture('saturn-center-soft-halo');
    for (var step = 0; step < 5; step++) {
      await tester.tap(find.byKey(ChartKey.cyclePrevious));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(ChartKey.cyclePrevious));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclePrevious), findsNothing);
    expect(find.byKey(ChartKey.cycleNext), findsOneWidget);
    await capture('first-period-previous-hidden');
    for (var step = 0; step < 8; step++) {
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(ChartKey.cycleNext), findsNothing);
    expect(find.byKey(ChartKey.cyclePrevious), findsOneWidget);
    await capture('last-period-next-hidden');
    for (var step = 0; step < 7; step++) {
      await tester.tap(find.byKey(ChartKey.cyclePrevious));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummaryDates), findsOneWidget);
    expect(
      tester
          .widget<LifelightMarkdown>(find.byKey(ChartKey.cycleMeaningMarkdown))
          .data,
      contains('**chú tâm**'),
    );
    await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    expect(
      text(ChartKey.cycleMeaningText),
      'Chọn một bước nhỏ để bắt đầu hôm nay.',
    );

    await tester.tap(find.byKey(ChartKey.lifeMapAction));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.lifeMapHouse(1)), findsOneWidget);
    await tester.drag(
      find.byKey(ChartKey.lifeMapScroll),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    final houseTop = tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy;
    await tester.tap(find.byKey(ChartKey.lifeMapPlanetsTab));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.lifeMapPlanet('rahu')), findsOneWidget);
    await tester.tap(find.byKey(ChartKey.lifeMapHousesTab));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(ChartKey.lifeMapHouse(1))).dy,
      closeTo(houseTop, .5),
    );
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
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
    await tester.pumpAndSettle();
    expect(repository.minorRequests, isEmpty);
    await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
    await tester.pump();
    expect(find.byKey(ChartKey.cyclesLoading), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesRetry), findsOneWidget);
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
  });
}
