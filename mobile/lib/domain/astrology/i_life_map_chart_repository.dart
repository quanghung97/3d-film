import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';

/// Reads the authenticated user's stored chart used by the Life Map detail
/// sheet.
abstract interface class ILifeMapChartRepository {
  /// Returns null when the backend has no persisted chart result yet.
  Future<PartnerChartResult?> loadChart();
}
