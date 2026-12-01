import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';

/// Reads the authenticated user's stored chart used by the Life Map detail
/// sheet.
abstract interface class ILifeMapChartRepository {
  /// Null is a cache miss; a non-null record can contain a valid null chart.
  Future<({PartnerChartResult? chart})?> readCachedChart();

  /// Null is a cache miss; an empty list is a cached empty result.
  Future<List<ChartLifePeriod>?> readCachedMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  });

  /// Returns null when the backend has no persisted chart result yet.
  ///
  /// [languageCode] selects localized chart content for this read without
  /// changing the authenticated account's saved language preference.
  Future<PartnerChartResult?> loadChart({String? languageCode});

  /// Computes minor periods inside a chart-provided parent window.
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  });
}
