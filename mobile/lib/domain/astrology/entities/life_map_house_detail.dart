import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

/// Facts captured from the selected house, independent of table order or locale.
final class LifeMapHouseDetail {
  const LifeMapHouseDetail({
    required this.mode,
    this.number,
    this.name,
    this.sign,
    this.meaning,
    this.planets,
  });

  final AstrologyMode mode;
  final int? number;
  final String? name;
  final ZodiacSign? sign;
  final String? meaning;

  AstrologyHouse get house => AstrologyHouse.fromNumber(number);

  /// Null means unavailable; an empty list means the house has no occupants.
  final List<PartnerChartPlanet>? planets;
}
