import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';

/// Presentation data needed to render one Life Map house row.
final class LifeMapHouseRowData {
  const LifeMapHouseRowData({
    required this.sourceIndex,
    required this.detail,
    this.number,
    this.title,
    this.meaning,
    this.sign,
    this.signLabel,
  });

  /// Original position in the source houses, retained when rows are sorted.
  final int sourceIndex;

  /// The backend house number, when supplied by the chart engine.
  final int? number;

  /// The display title for the house, such as its Sanskrit name or sign.
  final String? title;

  /// The backend-provided free-form meaning for the house.
  final String? meaning;

  /// The house's real zodiac sign, when supplied; drives the row's glyph.
  final ZodiacSign? sign;

  /// The sign's localized name in the chart's vocabulary, for the glyph's
  /// accessibility label.
  final String? signLabel;

  /// Original house facts captured before the display rows are sorted.
  final LifeMapHouseDetail detail;
}
