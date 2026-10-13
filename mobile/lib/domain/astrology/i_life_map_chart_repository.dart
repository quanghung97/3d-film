import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';

/// Reads the authenticated user's stored chart used by the Life Map detail
/// sheet.
abstract interface class ILifeMapChartRepository {
  /// Returns null when the backend has no persisted chart result yet.
  Future<PartnerChartResult?> loadChart();

  /// Computes minor periods inside a chart-provided parent window.
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  });
}
