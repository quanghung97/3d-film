import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';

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
  Object? failure;
  int loadCallCount = 0;

  /// Completes before the load resolves when set, so a test can assert what
  /// the table shows while the chart is still loading.
  Future<void>? pendingLoad;

  @override
  Future<PartnerChartResult?> loadChart() async {
    loadCallCount++;
    if (pendingLoad != null) await pendingLoad;
    if (failure != null) throw failure!;
    return chart;
  }
}
