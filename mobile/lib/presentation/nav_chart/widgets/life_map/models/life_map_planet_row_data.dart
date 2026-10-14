import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/life_map_planet_detail.dart';

/// Presentation data needed to render one Life Map planet row.
final class LifeMapPlanetRowData {
  const LifeMapPlanetRowData({
    required this.planet,
    required this.name,
    required this.position,
    required this.mansion,
    required this.detail,
  });

  /// The body this row describes; selects its artwork and test keys.
  final AstrologyPlanet planet;

  /// The body's name in the chart's astrology vocabulary.
  final String name;

  /// Localized "sign degree · house" line, with an em dash for unknown parts.
  final String position;

  /// Localized Nakshatra (Vedic) or lunar-mansion (Western) line.
  final String mansion;

  /// Original chart facts opened when this row is selected.
  final LifeMapPlanetDetail detail;
}
