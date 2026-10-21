import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_timeline.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycles_view.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import '../../../../support/fake_lifemap_chart_repository.dart';
import '../../../../support/chart_life_period_fixtures.dart';

void main() {
  testWidgets('tier switch during animation ignores disposed selection', (
    tester,
  ) async {
    final periods = sampleLifePeriods();
    final repository = FakeLifeMapChartRepository(
      chart: WesternPartnerChartResult(lifePeriods: periods),
    );
    await tester.pumpWidget(
      harness(
        BlocProvider(
          create: (_) =>
              LifeMapChartBloc(repository)
                ..add(const LifeMapChartEvent.started()),
          child: SingleChildScrollView(
            child: ChartLifeCyclesView(now: () => DateTime(2026, 6, 15)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleNext));
    await tester.pump(const Duration(milliseconds: 30));
    await tester.tap(find.byKey(ChartKey.cycleTab('antar')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryTitle)).data,
      'Moon',
    );
    await tester.tap(find.byKey(ChartKey.cycleTab('maha')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(ChartKey.cycleSummaryTitle)).data,
      'Venus',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('one arrow produces one settled callback', (tester) async {
    final periods = manyLifePeriods(5);
    var selectedId = periods.first.id;
    final calls = <String>[];
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: 390,
              child: ChartLifeCycleTimeline(
                periods: periods,
                selectedId: selectedId,
                mode: AstrologyMode.western,
                onSelected: (period) => setState(() {
                  calls.add(period.id);
                  selectedId = period.id;
                }),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ChartKey.cycleNext));
    await tester.pumpAndSettle();
    expect(calls, [periods[1].id]);
  });

  testWidgets('refresh insertion keeps selected ID centered', (tester) async {
    final original = manyLifePeriods(5);
    var periods = original.sublist(1);
    final selectedId = original[2].id;
    late StateSetter rebuild;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return SizedBox(
              width: 390,
              child: ChartLifeCycleTimeline(
                periods: periods,
                selectedId: selectedId,
                mode: AstrologyMode.western,
                onSelected: (_) {},
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    rebuild(() => periods = original);
    await tester.pumpAndSettle();
    final controller = tester
        .widget<PageView>(find.byKey(ChartKey.cyclesTimeline))
        .controller!;
    expect(controller.page, 2);
  });

  testWidgets('resize must not overshoot last requested destination', (
    tester,
  ) async {
    final periods = manyLifePeriods(9);
    var selectedId = periods.first.id;
    var width = 390.0;
    late StateSetter rebuild;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return SizedBox(
              width: width,
              child: ChartLifeCycleTimeline(
                periods: periods,
                selectedId: selectedId,
                mode: AstrologyMode.western,
                onSelected: (period) => setState(() => selectedId = period.id),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(ChartKey.cycleNext));
      await tester.pump(const Duration(milliseconds: 5));
    }
    rebuild(() => width = 320);
    await tester.pumpAndSettle();
    final controller = tester
        .widget<PageView>(find.byKey(ChartKey.cyclesTimeline))
        .controller!;
    expect(
      controller.page,
      lessThanOrEqualTo(5),
      reason: 'five next taps requested index 5, not a later page',
    );
    expect(selectedId, periods[controller.page!.round()].id);
  });
}

Widget harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (_, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Align(alignment: Alignment.topCenter, child: child),
    ),
  ),
);
