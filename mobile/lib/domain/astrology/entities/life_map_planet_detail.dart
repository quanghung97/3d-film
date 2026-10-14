import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';

/// Original planetary facts captured when a Life Map row is selected.
final class LifeMapPlanetDetail {
  const LifeMapPlanetDetail({
    required this.mode,
    required this.planet,
    this.house,
  });

  /// Calculation system of the source chart.
  final AstrologyMode mode;

  /// Source house number; null means the chart did not supply it.
  final int? house;

  /// Original placement, including system-specific mansion metadata.
  final PartnerChartPlanet planet;
}
