import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/i_life_map_chart_repository.dart';

final class FakeLifeMapChartRepository implements ILifeMapChartRepository {
  FakeLifeMapChartRepository({PartnerChartResult? chart})
    : chart = chart ?? defaultChart;

  static final PartnerChartResult defaultChart = VedicPartnerChartResult(
    houses: [
      for (var number = 1; number <= 12; number++)
        VedicPartnerChartHouse(
          house: number,
          sanskrit: 'House $number',
          meaning: 'Meaning $number',
        ),
    ],
  );

  PartnerChartResult? chart;
  ({PartnerChartResult? chart})? cachedChart;
  List<ChartLifePeriod>? cachedMinorPeriods;
  int readCachedChartCallCount = 0;
  int loadStoredCallCount = 0;

  @override
  Future<({PartnerChartResult? chart})?> readCachedChart() async {
    readCachedChartCallCount++;
    return cachedChart;
  }

  @override
  Future<List<ChartLifePeriod>?> readCachedMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => cachedMinorPeriods;

  Object? failure;
  int loadCallCount = 0;

  /// Completes before the load resolves when set, so a test can assert what
  /// the table shows while the chart is still loading.
  Future<void>? pendingLoad;

  List<ChartLifePeriod> minorPeriods = const [];
  Object? minorFailure;
  Future<void>? pendingMinorLoad;
  final minorRequests = <({ChartLifePeriod parent, AstrologyMode mode})>[];

  @override
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async {
    minorRequests.add((parent: parent, mode: mode));
    if (pendingMinorLoad != null) await pendingMinorLoad;
    if (minorFailure != null) throw minorFailure!;
    return minorPeriods;
  }

  @override
  Future<PartnerChartResult?> loadChart() async {
    loadCallCount++;
    if (pendingLoad != null) await pendingLoad;
    if (failure != null) throw failure!;
    return chart;
  }

  @override
  Future<PartnerChartResult?> loadStoredChart() async {
    loadStoredCallCount++;
    if (pendingLoad != null) await pendingLoad;
    if (failure != null) throw failure!;
    return chart;
  }
}
