import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycles_section.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

import '../../../../support/chart_life_period_fixtures.dart';
import '../../../../support/fake_lifemap_chart_repository.dart';

final _now = DateTime(2026, 6, 15, 10);

PartnerChartResult _western([List<dynamic>? periods]) =>
    WesternPartnerChartResult(
      lifePeriods: periods?.cast() ?? sampleLifePeriods(),
    );

String _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data!;

void main() {
  final periods = sampleLifePeriods();
  final venus = periods[0];
  final moon = venus.children[1];
  final sun2030 = periods[1];

  testWidgets(
    'loads the current parent and explicit mode on the default minor tier',
    (tester) async {
      _viewport(tester);
      final repository = _repo(_western())..minorPeriods = manyLifePeriods(9);
      await tester.pumpWidget(_harness(repository));
      await tester.pumpAndSettle();

      expect(repository.minorRequests, hasLength(1));
      expect(repository.minorRequests.single.parent.id, moon.id);
      expect(repository.minorRequests.single.mode, AstrologyMode.western);
      expect(find.byKey(ChartKey.cyclesSection), findsOneWidget);
      expect(_text(tester, ChartKey.cyclesTitle), 'Life cycles');
      expect(find.byKey(ChartKey.cyclesStatus), findsNothing);
      expect(find.byKey(ChartKey.cyclesTimeline), findsOneWidget);
      expect(_text(tester, ChartKey.cycleSummaryTitle), 'Mercury Minor-Period');
      expect(find.byKey(ChartKey.cycleTab('praty')), findsOneWidget);
      expect(find.byKey(ChartKey.cycleTab('antar')), findsOneWidget);
      expect(find.byKey(ChartKey.cycleTab('maha')), findsOneWidget);
      expect(
        tester.getCenter(find.byKey(ChartKey.cycleTab('maha'))).dx,
        lessThan(tester.getCenter(find.byKey(ChartKey.cycleTab('antar'))).dx),
      );
      expect(
        tester.getCenter(find.byKey(ChartKey.cycleTab('antar'))).dx,
        lessThan(tester.getCenter(find.byKey(ChartKey.cycleTab('praty'))).dx),
      );
      expect(
        tester.widget(find.byKey(ChartKey.cyclesTabs)),
        isA<AppSegmentedTabs>(),
      );
    },
  );

  testWidgets(
    'cycle summary uses gradient border, dark fill and a Priest action',
    (tester) async {
      _viewport(tester);
      await tester.pumpWidget(_harness(_repo(_western())));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AppSegmentedTabs>(find.byKey(ChartKey.cyclesTabs))
            .isTransparent,
        isFalse,
      );
      final border =
          tester
                  .widget<Container>(find.byKey(ChartKey.cycleSummary))
                  .decoration!
              as BoxDecoration;
      expect(border.gradient, isA<LinearGradient>());
      final fill =
          tester
                  .widget<Container>(find.byKey(ChartKey.cycleSummarySurface))
                  .decoration!
              as BoxDecoration;
      final background = fill.gradient! as LinearGradient;
      expect(background.begin, Alignment.bottomCenter);
      expect(background.end, Alignment.topCenter);
      expect(background.colors, const [Color(0xFF363636), Color(0xFF161616)]);
      expect(background.stops, const [0.0749, 1.0]);
      expect(background, AppGradients.lifeCycleBackground);
      final progress =
          tester
                  .widget<Container>(find.byKey(ChartKey.cycleProgressFill))
                  .decoration!
              as BoxDecoration;
      expect(progress.gradient, isA<LinearGradient>());
      expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
      expect(find.byKey(ChartKey.cyclePriestArt), findsOneWidget);
      final crop = tester.getRect(find.byKey(ChartKey.cyclePriestCrop));
      final art = tester.getRect(find.byKey(ChartKey.cyclePriestArt));
      expect(
        crop.top -
            tester.getBottomLeft(find.byKey(ChartKey.cycleSummaryHeader)).dy,
        closeTo(8, 0.5),
      );
      expect(art.height, greaterThanOrEqualTo(crop.height * 2.5));
      expect(art.center.dx, greaterThan(crop.center.dx));
      expect(art.right, closeTo(crop.right, 0.5));
      expect(art.top, lessThanOrEqualTo(crop.top));
      expect(find.byKey(ChartKey.cyclePriestTitle), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(ChartKey.cyclePriestTitle)).dx,
        closeTo(crop.left, 0.5),
        reason:
            'the Priest copy shares the card inset without its own line or padding',
      );
    },
  );

  for (final size in [const Size(320, 640), const Size(430, 932)]) {
    testWidgets('Priest dimensions adapt with ScreenUtil at ${size.width}', (
      tester,
    ) async {
      _viewport(tester, size: size);
      await tester.pumpWidget(_harness(_repo(_western())));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(ChartKey.cyclePriestArt)).width,
        closeTo(160.w, 0.5),
      );
      expect(
        tester.widget<Icon>(find.byKey(ChartKey.cyclePriestChevron)).size,
        closeTo(22.r, 0.5),
      );
      expect(
        tester.getSize(find.byKey(ChartKey.cyclePriestCrop)).height,
        greaterThanOrEqualTo(80.h),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('shimmer dimensions adapt with ScreenUtil at ${size.width}', (
      tester,
    ) async {
      _viewport(tester, size: size);
      final gate = Completer<void>();
      final repository = _repo(_western())..pendingMinorLoad = gate.future;
      await tester.pumpWidget(_harness(repository));
      await tester.pump();
      await tester.pump();
      expect(
        tester.getSize(find.byKey(ChartKey.cycleSkeletonArt)),
        Size.square(68.r),
      );
      expect(tester.takeException(), isNull);
      gate.complete();
      await tester.pumpAndSettle();
    });
  }

  testWidgets('minor loading, failure and retry retain the parent window', (
    tester,
  ) async {
    _viewport(tester);
    final gate = Completer<void>();
    final repository = _repo(_western())
      ..pendingMinorLoad = gate.future
      ..minorFailure = const AppFailure(AppFailureReason.network);
    await tester.pumpWidget(_harness(repository));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(ChartKey.cyclesLoading), findsOneWidget);
    expect(find.byKey(ChartKey.cycleSkeletonTimeline), findsOneWidget);
    expect(find.byKey(ChartKey.cycleSkeletonSummary), findsOneWidget);
    expect(find.byKey(ChartKey.cycleAskPriest), findsNothing);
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
    expect(repository.minorRequests.last.parent.id, moon.id);
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
  });

  testWidgets(
    'minor selection and scroll survive tier switches without refetch',
    (tester) async {
      _viewport(tester);
      final minors = manyLifePeriods(9);
      final repository = _repo(_western())..minorPeriods = minors;
      await tester.pumpWidget(_harness(repository));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleItem(minors[1].id)));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(ChartKey.cyclesTimeline),
        const Offset(-150, 0),
      );
      await tester.pumpAndSettle();
      final before = tester
          .widget<SingleChildScrollView>(find.byKey(ChartKey.cyclesTimeline))
          .controller!
          .offset;
      expect(before, greaterThan(0));
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleRing(minors[1].id)), findsOneWidget);
      expect(
        tester
            .widget<SingleChildScrollView>(find.byKey(ChartKey.cyclesTimeline))
            .controller!
            .offset,
        closeTo(before, 0.5),
      );
      expect(repository.minorRequests, hasLength(1));
    },
  );

  testWidgets('selecting a sub-period requests its window when minor opens', (
    tester,
  ) async {
    _viewport(tester);
    final repository = _repo(_western())..minorPeriods = manyLifePeriods(9);
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleItem(venus.children.first.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
    await tester.pumpAndSettle();
    expect(repository.minorRequests, hasLength(2));
    expect(repository.minorRequests.last.parent.id, venus.children.first.id);
    expect(repository.minorRequests.last.mode, AstrologyMode.western);
  });

  testWidgets(
    'sub-period tier lists the current major\'s children, current selected',
    (tester) async {
      _viewport(tester);
      await tester.pumpWidget(_harness(_repo(_western())));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
      await tester.pumpAndSettle();

      expect(find.byKey(ChartKey.cyclesTimeline), findsOneWidget);
      for (final child in venus.children) {
        expect(find.byKey(ChartKey.cycleItem(child.id)), findsOneWidget);
      }
      expect(
        find.byKey(ChartKey.cycleItem(sun2030.children[0].id)),
        findsNothing,
      );
      expect(find.byKey(ChartKey.cycleRing(moon.id)), findsOneWidget);
      expect(_text(tester, ChartKey.cycleSummaryTitle), 'Moon Sub-Period');
      expect(
        _text(tester, ChartKey.cycleCountdown),
        '3 years 6 months 17 days remaining',
      );
      expect(
        _text(tester, ChartKey.cycleElapsed),
        'Elapsed ${moon.elapsedPercentAt(_now)}%',
      );
      expect(
        _text(tester, ChartKey.cycleRemaining),
        'Remaining ${moon.remainingPercentAt(_now)}%',
      );
      expect(find.byKey(ChartKey.cycleProgress), findsOneWidget);
    },
  );

  testWidgets('selecting a major then switching tier drills into that major', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_repo(_western())));
    await tester.pump();
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();

    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Venus Period');
    await tester.tap(find.byKey(ChartKey.cycleItem(sun2030.id)));
    await tester.pumpAndSettle();
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun Period');
    expect(
      _text(tester, ChartKey.cycleCountdown),
      'Starts in 3 years 6 months 17 days',
    );
    expect(find.byKey(ChartKey.cycleElapsed), findsNothing);
    expect(find.byKey(ChartKey.cycleRemaining), findsNothing);

    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    for (final child in sun2030.children) {
      expect(find.byKey(ChartKey.cycleItem(child.id)), findsOneWidget);
    }
    expect(find.byKey(ChartKey.cycleItem(moon.id)), findsNothing);
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Mars Sub-Period');
  });

  testWidgets('a past period shows Ended and no remaining labels', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_repo(_western()), now: DateTime(2040)));
    await tester.pump();
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();

    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun Period');
    expect(_text(tester, ChartKey.cycleCountdown), 'Ended');
    expect(find.byKey(ChartKey.cycleRemaining), findsNothing);
  });

  testWidgets('tapping another timeline item moves the selection and summary', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_repo(_western())));
    await tester.pump();
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleItem(venus.children[0].id)));
    await tester.pumpAndSettle();

    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun Sub-Period');
    expect(_text(tester, ChartKey.cycleCountdown), 'Ended');
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
  });

  testWidgets('timeline scrolls horizontally and reveals the current period', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(
      _harness(_repo(_western(manyLifePeriods(15))), now: DateTime(2140, 6)),
    );
    await tester.pump();
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();

    final scroll = tester.widget<SingleChildScrollView>(
      find.byKey(ChartKey.cyclesTimeline),
    );
    expect(scroll.scrollDirection, Axis.horizontal);
    final current = manyLifePeriods(15)[14];
    final rect = tester.getRect(find.byKey(ChartKey.cycleItem(current.id)));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(390));
  });

  testWidgets('shows a loading state until the chart resolves', (tester) async {
    final gate = Completer<void>();
    final repo = _repo(_western())..pendingLoad = gate.future;
    _viewport(tester);
    await tester.pumpWidget(_harness(repo));
    await tester.pump();
    expect(find.byKey(ChartKey.cyclesLoading), findsOneWidget);
    expect(find.byKey(ChartKey.cycleSkeletonTimeline), findsOneWidget);
    expect(find.byKey(ChartKey.cycleSkeletonSummary), findsOneWidget);
    expect(find.byKey(ChartKey.cycleAskPriest), findsNothing);
    gate.complete();
    await tester.pump();
    expect(find.byKey(ChartKey.cyclesLoading), findsNothing);
  });

  testWidgets('shows a failure with retry that reloads', (tester) async {
    _viewport(tester);
    final failing = _repo(_western())
      ..failure = const AppFailure(AppFailureReason.network);
    await tester.pumpWidget(_harness(failing));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(ChartKey.cyclesRetry), findsOneWidget);
    failing.failure = null;
    await tester.tap(find.byKey(ChartKey.cyclesRetry));
    await tester.pump();
    await tester.pump();
    expect(failing.loadCallCount, 2);
    expect(find.byKey(ChartKey.cyclesRetry), findsNothing);
  });

  testWidgets('a chart with no periods shows the unavailable message', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_repo(const WesternPartnerChartResult())));
    await tester.pump();
    expect(
      _text(tester, ChartKey.cyclesStatus),
      'No life cycle data is available yet.',
    );
  });

  testWidgets('localizes title and Vedic level names', (tester) async {
    _viewport(tester);
    await tester.pumpWidget(
      _harness(
        _repo(VedicPartnerChartResult(lifePeriods: sampleLifePeriods())),
        locale: const Locale('vi'),
      ),
    );
    await tester.pump();
    expect(_text(tester, ChartKey.cyclesTitle), 'Chu kỳ cuộc đời');
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummaryTitle), findsOneWidget);
    expect(
      _text(tester, ChartKey.cycleSummaryTitle).endsWith('Đại vận'),
      isTrue,
    );
  });

  testWidgets('cosmic surfaces use readable light text, not light-theme ink', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_repo(_western())));
    await tester.pump();
    final status = find.byKey(ChartKey.cyclesStatus);
    final colors = tester.element(status).appColors;
    expect(
      tester.widget<Text>(status).style?.color,
      colors.text.base.whiteSecondary,
    );
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryTitle)).style?.color,
      colors.text.base.white,
    );
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryDates)).style?.color,
      colors.text.base.whiteSecondary,
    );
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleElapsed)).style?.color,
      colors.text.base.whiteSecondary,
    );
    expect(
      tester
          .widget<Text>(find.byKey(ChartKey.cycleName(venus.children[0].id)))
          .style
          ?.color,
      colors.text.base.white,
    );
  });

  testWidgets(
    'one continuous timeline rail spans the viewport through planet centers',
    (tester) async {
      _viewport(tester);
      await tester.pumpWidget(_harness(_repo(_western())));
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
      await tester.pumpAndSettle();
      final rail = find.byKey(ChartKey.cyclesConnector);
      expect(rail, findsOneWidget);
      final railRect = tester.getRect(rail);
      final viewport = tester.getRect(find.byKey(ChartKey.cyclesTimeline));
      expect(railRect.top, greaterThanOrEqualTo(viewport.top));
      expect(railRect.bottom, lessThanOrEqualTo(viewport.bottom));
      expect(railRect.width, greaterThanOrEqualTo(viewport.width - 16));
      for (final period in venus.children) {
        final ring = tester.getRect(find.byKey(ChartKey.cycleRing(period.id)));
        expect(ring.center.dy, closeTo(railRect.center.dy, 0.5));
        expect(railRect.top, lessThanOrEqualTo(ring.top - 12));
        expect(railRect.bottom, greaterThanOrEqualTo(ring.bottom + 12));
      }
    },
  );

  testWidgets(
    'the rail stays behind unselected artwork instead of a circular cutout',
    (tester) async {
      _viewport(tester);
      await tester.pumpWidget(
        _harness(_repo(_western(manyLifePeriods(7))), now: DateTime(2001)),
      );
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      final finder = find.byKey(ChartKey.cyclesConnector);
      final size = tester.getSize(finder);
      final recorder = ui.PictureRecorder();
      tester.widget<CustomPaint>(finder).painter!.paint(Canvas(recorder), size);
      final picture = recorder.endRecording();
      await tester.runAsync(() async {
        final image = await picture.toImage(
          size.width.ceil(),
          size.height.ceil(),
        );
        final pixels = (await image.toByteData())!;
        final x = (size.width / 7 * 5.5).floor();
        final y = (size.height / 2).floor();
        expect(
          pixels.getUint8((y * image.width + x) * 4 + 3),
          greaterThan(100),
        );
        image.dispose();
        picture.dispose();
      });
    },
  );

  testWidgets(
    'six periods fit the viewport and selected joins sit on the ring edges',
    (tester) async {
      _viewport(tester);
      final periods = manyLifePeriods(9);
      await tester.pumpWidget(
        _harness(_repo(_western(periods)), now: DateTime(2001)),
      );
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      final viewport = tester.getRect(find.byKey(ChartKey.cyclesTimeline));
      final first = tester.getRect(
        find.byKey(ChartKey.cycleItem(periods.first.id)),
      );
      final sixth = tester.getRect(
        find.byKey(ChartKey.cycleItem(periods[5].id)),
      );
      expect(first.width * 6, closeTo(viewport.width, 0.5));
      expect(sixth.right, lessThanOrEqualTo(viewport.right + 0.5));
      final ring = tester.getRect(
        find.byKey(ChartKey.cycleRing(periods.first.id)),
      );
      final left = find.byKey(ChartKey.cycleJoinLeft(periods.first.id));
      final right = find.byKey(ChartKey.cycleJoinRight(periods.first.id));
      expect(left, findsOneWidget);
      expect(right, findsOneWidget);
      expect(tester.getCenter(left).dx, closeTo(ring.left, 0.5));
      expect(tester.getCenter(right).dx, closeTo(ring.right, 0.5));
      expect(tester.getCenter(left).dy, closeTo(ring.center.dy, 0.5));
    },
  );

  testWidgets('timeline uses compact artwork and existing caption tokens', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_repo(_western())));
    await tester.pump();
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(ChartKey.cycleRing(moon.id))).width, 44);
    expect(tester.getSize(find.byKey(ChartKey.cycleArt(moon.id))).width, 30);
    expect(
      tester
          .widget<Text>(find.byKey(ChartKey.cycleName(moon.id)))
          .style
          ?.fontSize,
      10,
    );
    expect(
      tester
          .widget<Text>(find.byKey(ChartKey.cycleYears(moon.id)))
          .style
          ?.fontSize,
      10,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone the countdown sits to the right of the title', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness(_repo(_western())));
    await tester.pump();
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();

    final title = tester.getRect(find.byKey(ChartKey.cycleSummaryTitle));
    final countdown = tester.getRect(find.byKey(ChartKey.cycleCountdown));
    expect(countdown.left, greaterThanOrEqualTo(title.right));
    expect(countdown.top, lessThan(title.bottom));
  });

  testWidgets(
    'large text reflows the countdown under the title and wraps names',
    (tester) async {
      _viewport(tester, size: const Size(320, 640));
      await tester.pumpWidget(
        _harness(_repo(_western()), textScaler: const TextScaler.linear(1.8)),
      );
      await tester.pump();
      await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
      await tester.pumpAndSettle();

      final title = tester.getRect(find.byKey(ChartKey.cycleSummaryTitle));
      final countdown = tester.getRect(find.byKey(ChartKey.cycleCountdown));
      expect(countdown.top, greaterThanOrEqualTo(title.bottom));
      expect(
        tester.widget<Text>(find.byKey(ChartKey.cycleName(moon.id))).maxLines,
        isNull,
      );
    },
  );

  testWidgets('narrow screen with large text does not overflow', (
    tester,
  ) async {
    _viewport(tester, size: const Size(320, 640));
    await tester.pumpWidget(
      _harness(_repo(_western()), textScaler: const TextScaler.linear(1.8)),
    );
    await tester.pump();
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

FakeLifeMapChartRepository _repo(PartnerChartResult chart) =>
    FakeLifeMapChartRepository(chart: chart);

Widget _harness(
  FakeLifeMapChartRepository repository, {
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
  DateTime? now,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: Scaffold(
        body: SingleChildScrollView(
          child: ChartLifeCyclesSection(
            createChartBloc: () => LifeMapChartBloc(repository),
            now: () => now ?? _now,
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
