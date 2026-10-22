import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycles_section.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

import '../../../../support/chart_life_period_fixtures.dart';
import '../../../../support/fake_lifemap_chart_repository.dart';
import '../../../../visual/ui_evidence_capture.dart';

final _now = DateTime(2026, 6, 15, 10);

String _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data!;

void main() {
  setUpAll(loadUiEvidenceFonts);
  final periods = sampleLifePeriods();
  final venus = periods.first;
  final moon = venus.children[1];
  final sun2030 = periods.last;

  testWidgets('cached cycles stay visible and selected during equal refresh', (
    tester,
  ) async {
    _viewport(tester);
    final remote = Completer<void>();
    final repository = _repo()
      ..cachedChart = (chart: _repo().chart)
      ..pendingLoad = remote.future;
    await _pumpMajor(tester, _harness(repository));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesLoading), findsNothing);
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Venus');
    await tester.tap(find.byKey(ChartKey.cycleNext));
    await tester.pumpAndSettle();
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun');
    await _captureCyclesCache(tester, 'cached-before-server');
    remote.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesLoading), findsNothing);
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun');
    await _captureCyclesCache(tester, 'equal-server-retains-selection');
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens minor cycles first without a duplicate section title', (
    tester,
  ) async {
    _viewport(tester);
    final repository = _repo()..minorPeriods = manyLifePeriods(9);
    await tester.pumpWidget(_harness(repository, locale: const Locale('vi')));
    await tester.pumpAndSettle();
    await _captureCyclesCache(tester, 'after-minor-default');
    final tabs = tester.widget<AppSegmentedTabs>(
      find.byKey(ChartKey.cyclesTabs),
    );
    expect(tabs.items.map((item) => item.label), [
      'Tiểu tiểu vận',
      'Tiểu vận',
      'Đại vận',
    ]);
    expect(tabs.selectedIndex, 0);
    expect(find.byKey(ChartKey.cyclesTitle), findsNothing);
    expect(repository.minorRequests.single.parent.id, moon.id);
    expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('major tab retains current-period selection and geometry', (
    tester,
  ) async {
    _viewport(tester);
    final repository = _repo();
    await _pumpMajor(tester, _harness(repository));
    await tester.pumpAndSettle();
    expect(repository.minorRequests.single.parent.id, moon.id);
    expect(find.byKey(ChartKey.cyclesTitle), findsNothing);
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Venus');
    expect(_text(tester, ChartKey.cycleSummaryYears), '2010–2030');
    expect(
      _text(tester, ChartKey.cycleSummaryDates),
      '01/01/2010 – 01/01/2030',
    );
    expect(
      _text(tester, ChartKey.cycleCountdown),
      '3 years 6 months 17 days remaining',
    );
    expect(find.byKey(ChartKey.cycleAskPriest), findsOneWidget);
    expect(find.byKey(ChartKey.cyclesConnector), findsNothing);
    expect(find.byKey(ChartKey.cycleProgress), findsNothing);
    final center = tester.getRect(find.byKey(ChartKey.cycleRing(venus.id)));
    expect(center.size, const Size.square(150));
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(venus.id))),
      const Size.square(100),
    );
    expect(center.center.dx, closeTo(195, 0.5));
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(sun2030.id))),
      const Size.square(64),
    );
    expect(
      tester.getTopLeft(find.byKey(ChartKey.cycleRing(sun2030.id))).dy -
          center.top,
      closeTo(42, 0.5),
    );
  });

  testWidgets(
    'uses responsive planet sizes and places neighbors nearer corners',
    (tester) async {
      _viewport(tester, size: const Size(430, 932));
      await _pumpMajor(
        tester,
        _harness(_repo(manyLifePeriods(5)), now: DateTime(2021)),
      );
      await tester.pumpAndSettle();
      final items = manyLifePeriods(5);
      final center = tester.getRect(find.byKey(ChartKey.cycleArt(items[2].id)));
      final left = tester.getRect(find.byKey(ChartKey.cycleArt(items[1].id)));
      final right = tester.getRect(find.byKey(ChartKey.cycleArt(items[3].id)));
      final viewport = tester.getRect(find.byKey(ChartKey.cyclesTimeline));
      expect(center.width, closeTo(100.r, .001));
      expect(center.height, closeTo(100.r, .001));
      expect(left.width, closeTo(64.r, .001));
      expect(right.width, closeTo(64.r, .001));
      expect(left.center.dx, lessThanOrEqualTo(viewport.left + .5));
      expect(right.center.dx, greaterThanOrEqualTo(viewport.right - .5));
      expect(center.center.dx, closeTo(viewport.center.dx, .5));
    },
  );

  testWidgets(
    'Saturn stays larger at either corner without enlarging its halo',
    (tester) async {
      _viewport(tester, size: const Size(430, 932));
      final saturn = ChartLifePeriod(
        planet: AstrologyPlanet.saturn,
        start: DateTime.utc(2020),
        end: DateTime.utc(2030),
      );
      final items = [
        ChartLifePeriod(
          planet: AstrologyPlanet.jupiter,
          start: DateTime.utc(2010),
          end: DateTime.utc(2020),
        ),
        saturn,
        ChartLifePeriod(
          planet: AstrologyPlanet.mercury,
          start: DateTime.utc(2030),
          end: DateTime.utc(2040),
        ),
      ];
      await _pumpMajor(tester, _harness(_repo(items), now: DateTime(2015)));
      await tester.pumpAndSettle();
      double size() =>
          tester.getSize(find.byKey(ChartKey.cycleArt(saturn.id))).width;
      expect(size(), closeTo(80.r, .001));
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
      expect(size(), closeTo(120.r, .001));
      expect(
        tester.getSize(find.byKey(ChartKey.cycleHalo(saturn.id))).width,
        closeTo(150.r, .001),
      );
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
      expect(size(), closeTo(80.r, .001));
      expect(
        tester.getSize(find.byKey(ChartKey.cycleHalo(saturn.id))).width,
        closeTo(120.r, .001),
      );
    },
  );

  testWidgets('yellow blur is subdued without fading the planet artwork', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(tester, _harness(_repo()));
    await tester.pumpAndSettle();
    for (final period in periods) {
      expect(
        tester
            .widget<Opacity>(find.byKey(ChartKey.cycleHalo(period.id)))
            .opacity,
        .6,
      );
    }
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(venus.id))).width,
      100.r,
    );
  });

  testWidgets(
    'period name years dates and countdown follow an unfinished swipe',
    (tester) async {
      _viewport(tester);
      await _pumpMajor(tester, _harness(_repo()));
      await tester.pumpAndSettle();
      final keys = [
        ChartKey.cycleSummaryTitle,
        ChartKey.cycleSummaryYears,
        ChartKey.cycleSummaryDates,
        ChartKey.cycleCountdown,
      ];
      final positions = {
        for (final key in keys) key: tester.getTopLeft(find.byKey(key)),
      };
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
      );
      await gesture.moveBy(const Offset(-20, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-55, 0));
      await tester.pump();
      for (final key in keys) {
        expect(
          tester.getTopLeft(find.byKey(key)).dx,
          lessThan(positions[key]!.dx),
          reason: '$key follows the moving planet before snapping',
        );
      }
      expect(_text(tester, ChartKey.cycleSummaryTitle), 'Venus');
      await gesture.moveBy(const Offset(-70, 0));
      await tester.pump();
      expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun');
      expect(_text(tester, ChartKey.cycleSummaryYears), '2030–2036');
      expect(
        _text(tester, ChartKey.cycleSummaryDates),
        '01/01/2030 – 01/01/2036',
      );
      expect(
        _text(tester, ChartKey.cycleCountdown),
        'Starts in 3 years 6 months 17 days',
      );
      await gesture.moveBy(const Offset(145, 0));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();
      for (final key in keys) {
        expect(
          tester.getTopLeft(find.byKey(key)).dx,
          closeTo(positions[key]!.dx, .01),
        );
        expect(find.byKey(key), findsOneWidget);
      }
      expect(_text(tester, ChartKey.cycleSummaryTitle), 'Venus');
    },
  );

  testWidgets('endpoint chevrons follow the live page before release', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(tester, _harness(_repo()));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(ChartKey.cyclesTimeline)),
    );
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-140, 0));
    await tester.pump();
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun');
    expect(find.byKey(ChartKey.cycleNext), findsNothing);
    expect(find.byKey(ChartKey.cyclePrevious), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('swipe snaps, enlarges new center and synchronizes details', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(tester, _harness(_repo()));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(ChartKey.cyclesTimeline),
      const Offset(-190, 0),
    );
    await tester.pumpAndSettle();
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun');
    expect(_text(tester, ChartKey.cycleSummaryYears), '2030–2036');
    expect(
      _text(tester, ChartKey.cycleCountdown),
      'Starts in 3 years 6 months 17 days',
    );
    expect(
      tester.getCenter(find.byKey(ChartKey.cycleRing(sun2030.id))).dx,
      closeTo(195, 0.5),
    );
    expect(
      tester.getSize(find.byKey(ChartKey.cycleArt(sun2030.id))).width,
      100,
    );
    expect(tester.getSize(find.byKey(ChartKey.cycleArt(venus.id))).width, 64);
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byKey(ChartKey.cycleItem(sun2030.id))),
      matchesSemantics(
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
        label: 'Sun 2030–2036',
      ),
    );
    semantics.dispose();
  });

  testWidgets(
    'side tap interpolates before settling with unique summary keys',
    (tester) async {
      _viewport(tester);
      await _pumpMajor(tester, _harness(_repo()));
      await tester.pumpAndSettle();
      final side = tester.getRect(find.byKey(ChartKey.cycleItem(sun2030.id)));
      await tester.tapAt(Offset(side.left + 12, side.center.dy));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final growing = tester
          .getSize(find.byKey(ChartKey.cycleArt(sun2030.id)))
          .width;
      expect(growing, greaterThan(64));
      expect(growing, lessThan(100));
      expect(find.byKey(ChartKey.cycleSummaryTitle), findsOneWidget);
      await tester.pumpAndSettle();
      expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'arrows stop at endpoints and repeated taps advance pending target',
    (tester) async {
      _viewport(tester);
      final many = manyLifePeriods(5);
      await _pumpMajor(tester, _harness(_repo(many), now: DateTime(2001)));
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cyclePrevious), findsNothing);
      final titleX = tester
          .getCenter(find.byKey(ChartKey.cycleSummaryTitle))
          .dx;
      expect(titleX, closeTo(195, .5));
      final semantics = tester.ensureSemantics();
      final material = MaterialLocalizations.of(
        tester.element(find.byKey(ChartKey.cyclesSection)),
      );
      expect(
        tester.getSemantics(find.byKey(ChartKey.cyclesSection)).toStringDeep(),
        isNot(contains(material.previousPageTooltip)),
      );
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
      expect(_text(tester, ChartKey.cycleSummaryYears), '2020–2030');
      await tester.tap(find.byKey(ChartKey.cyclePrevious));
      await tester.pumpAndSettle();
      expect(_text(tester, ChartKey.cycleSummaryYears), '2010–2020');
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(ChartKey.cycleNext));
        await tester.pumpAndSettle();
      }
      expect(_text(tester, ChartKey.cycleSummaryYears), '2040–2050');
      expect(find.byKey(ChartKey.cycleNext), findsNothing);
      expect(find.byKey(ChartKey.cyclePrevious), findsOneWidget);
      expect(
        tester.getCenter(find.byKey(ChartKey.cycleSummaryTitle)).dx,
        closeTo(titleX, .01),
      );
      await tester.drag(
        find.byKey(ChartKey.cyclesTimeline),
        const Offset(-250, 0),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, ChartKey.cycleSummaryYears), '2040–2050');
      expect(find.byKey(ChartKey.cycleNext), findsNothing);
      expect(
        tester.getCenter(find.byKey(ChartKey.cycleArt(many.last.id))).dx,
        closeTo(195, 0.5),
      );
      semantics.dispose();
    },
  );

  testWidgets('swiping interrupts an in-flight arrow without stale selection', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(
      tester,
      _harness(_repo(manyLifePeriods(5)), now: DateTime(2021)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleNext));
    await tester.pump(const Duration(milliseconds: 30));
    await tester.drag(
      find.byKey(ChartKey.cyclesTimeline),
      const Offset(240, 0),
    );
    await tester.pumpAndSettle();
    final page = tester
        .widget<PageView>(find.byKey(ChartKey.cyclesTimeline))
        .controller!
        .page!
        .round();
    expect(
      _text(tester, ChartKey.cycleSummaryYears),
      '${2000 + page * 10}–${2010 + page * 10}',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('current default is chronological even with unordered overlaps', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(tester, _harness(_repo([venus, ...venus.children])));
    await tester.pumpAndSettle();
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Moon');
    expect(tester.getSize(find.byKey(ChartKey.cycleArt(moon.id))).width, 100);
  });

  testWidgets('single period is centered and cannot advance', (tester) async {
    _viewport(tester);
    await _pumpMajor(tester, _harness(_repo([venus])));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclePrevious), findsNothing);
    expect(find.byKey(ChartKey.cycleNext), findsNothing);
    await tester.drag(
      find.byKey(ChartKey.cyclesTimeline),
      const Offset(-250, 0),
    );
    await tester.pumpAndSettle();
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Venus');
  });

  testWidgets(
    'minor loading failure and retry retain current parent and mode',
    (tester) async {
      _viewport(tester);
      final gate = Completer<void>();
      final repository = _repo()
        ..pendingMinorLoad = gate.future
        ..minorFailure = const AppFailure(AppFailureReason.network);
      await tester.pumpWidget(_harness(repository));
      await tester.pump();
      await tester.pump();
      expect(repository.minorRequests.single.parent.id, moon.id);
      expect(repository.minorRequests.single.mode, AstrologyMode.western);
      expect(find.byKey(ChartKey.cyclesLoading), findsOneWidget);
      expect(find.byKey(ChartKey.cycleSkeletonArt), findsOneWidget);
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
      expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
    },
  );

  testWidgets(
    'minor selection restores by ID after tier switch without refetch',
    (tester) async {
      _viewport(tester);
      final repository = _repo()..minorPeriods = manyLifePeriods(9);
      await _pumpMajor(tester, _harness(repository));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pumpAndSettle();
      final selected = _text(tester, ChartKey.cycleSummaryYears);
      await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
      await tester.pumpAndSettle();
      expect(_text(tester, ChartKey.cycleSummaryYears), selected);
      expect(repository.minorRequests, hasLength(1));
    },
  );

  testWidgets('changing major clears children and opens its own subperiods', (
    tester,
  ) async {
    _viewport(tester);
    await _pumpMajor(tester, _harness(_repo()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleNext));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(_text(tester, ChartKey.cycleSummaryTitle), 'Mars');
    expect(find.byKey(ChartKey.cycleItem(moon.id)), findsNothing);
  });

  testWidgets('selected subperiod supplies minor request only when opened', (
    tester,
  ) async {
    _viewport(tester);
    final repository = _repo()..minorPeriods = manyLifePeriods(9);
    await _pumpMajor(tester, _harness(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cyclePrevious));
    await tester.pumpAndSettle();
    expect(repository.minorRequests.single.parent.id, moon.id);
    await tester.tap(find.byKey(ChartKey.cycleTab('praty')));
    await tester.pumpAndSettle();
    expect(repository.minorRequests, hasLength(2));
    expect(repository.minorRequests.last.parent.id, venus.children.first.id);
  });

  testWidgets('chart loading failure retry and empty states remain available', (
    tester,
  ) async {
    _viewport(tester);
    final gate = Completer<void>();
    final repository = _repo()
      ..pendingLoad = gate.future
      ..failure = const AppFailure(AppFailureReason.network);
    await tester.pumpWidget(_harness(repository));
    await tester.pump();
    expect(find.byKey(ChartKey.cyclesLoading), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesRetry), findsOneWidget);
    repository
      ..failure = null
      ..pendingLoad = null
      ..chart = const WesternPartnerChartResult();
    await tester.tap(find.byKey(ChartKey.cyclesRetry));
    await tester.pumpAndSettle();
    expect(repository.loadCallCount, 2);
    expect(
      _text(tester, ChartKey.cyclesStatus),
      'No life cycle data is available yet.',
    );
  });

  testWidgets('past status and empty subperiod are localized', (tester) async {
    _viewport(tester);
    await _pumpMajor(
      tester,
      _harness(
        _repo([
          ChartLifePeriod(
            planet: venus.planet,
            start: venus.start,
            end: venus.end,
          ),
        ]),
        now: DateTime(2040),
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesTitle), findsNothing);
    expect(_text(tester, ChartKey.cycleCountdown), isNotEmpty);
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(find.byKey(ChartKey.cyclesStatus), findsOneWidget);
    expect(find.byKey(ChartKey.cycleAskPriest), findsNothing);
  });

  testWidgets(
    'reduced motion selects immediately and locale rebuild preserves ID',
    (tester) async {
      _viewport(tester);
      final repository = _repo();
      await _pumpMajor(tester, _harness(repository, reducedMotion: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pump();
      expect(_text(tester, ChartKey.cycleSummaryTitle), 'Sun');
      await _pumpMajor(
        tester,
        _harness(repository, reducedMotion: true, locale: const Locale('vi')),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, ChartKey.cycleSummaryYears), '2030–2036');
      expect(find.byKey(ChartKey.cyclesTitle), findsNothing);
    },
  );

  for (final size in [
    const Size(320, 640),
    const Size(390, 844),
    const Size(844, 390),
    const Size(1024, 768),
  ]) {
    testWidgets('fits ${size.width} with large localized text and safe area', (
      tester,
    ) async {
      _viewport(tester, size: size);
      await _pumpMajor(
        tester,
        _harness(
          _repo(),
          textScaler: const TextScaler.linear(1.8),
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ChartKey.cycleSummary), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(ChartKey.cycleCountdown)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byKey(ChartKey.cycleSummaryDates)).dy,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _pumpMajor(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
  if (find.byKey(ChartKey.cycleTab('maha')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
  }
}

FakeLifeMapChartRepository _repo([List<ChartLifePeriod>? periods]) =>
    FakeLifeMapChartRepository(
      chart: WesternPartnerChartResult(
        lifePeriods: periods ?? sampleLifePeriods(),
      ),
    );

Widget _harness(
  FakeLifeMapChartRepository repository, {
  Locale locale = const Locale('en'),
  TextScaler textScaler = TextScaler.noScaling,
  DateTime? now,
  bool reducedMotion = false,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: textScaler,
          disableAnimations: reducedMotion,
          padding: const EdgeInsets.only(top: 24, bottom: 20),
        ),
        child: RepaintBoundary(
          key: _cyclesCacheEvidence,
          child: Scaffold(
            backgroundColor: const Color(0xFF101820),
            body: SafeArea(
              child: SingleChildScrollView(
                child: ChartLifeCyclesSection(
                  createChartBloc: () => LifeMapChartBloc(repository),
                  now: () => now ?? _now,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

const _cyclesCacheEvidence = ValueKey<String>('test.cyclesCacheEvidence');

Future<void> _captureCyclesCache(WidgetTester tester, String state) async {
  if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
  await tester.runAsync(() async {
    final context = tester.element(find.byKey(_cyclesCacheEvidence));
    await Future.wait([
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
    ]);
  });
  await tester.pump();
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      _cyclesCacheEvidence,
      screen: 'life-cycles',
      state: state,
      locale: Localizations.localeOf(
        tester.element(find.byKey(_cyclesCacheEvidence)),
      ).languageCode,
      theme: 'western',
    ),
  );
}

void _viewport(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
