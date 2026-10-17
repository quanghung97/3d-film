import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/astrology/models/responses/chart_life_period_mapping.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';

part 'pratyantardasha_response.freezed.dart';
part 'pratyantardasha_response.g.dart';

/// `data` of POST /vedic/pratyantardasha.
@freezed
abstract class PratyantardashaResponse with _$PratyantardashaResponse {
  const factory PratyantardashaResponse({
    /// Computed periods in chronological order; wire spelling is
    /// `pratyantardasas`.
    required List<PratyantardashaItem> pratyantardasas,
  }) = _PratyantardashaResponse;

  factory PratyantardashaResponse.fromJson(Map<String, dynamic> json) =>
      _$PratyantardashaResponseFromJson(json);
}

/// One computed tier-3 period.
@freezed
abstract class PratyantardashaItem with _$PratyantardashaItem {
  const factory PratyantardashaItem({
    /// Ruling planet. The wire accepts the canonical names plus the "North
    /// Node" and "South Node" aliases, which decode to Rahu and Ketu.
    required AstrologyPlanet planet,

    /// First day of the period as a `YYYY-MM-DD` calendar date.
    required String startDate,

    /// End of the period as a `YYYY-MM-DD` calendar date.
    required String endDate,

    /// Optional localized Markdown or plain text, keyed by language code.
    /// Missing or null when the backend has no interpretation for this period.
    Map<String, String>? meaning,
  }) = _PratyantardashaItem;

  factory PratyantardashaItem.fromJson(Map<String, dynamic> json) =>
      _$PratyantardashaItemFromJson(_canonicalNodes(json));
}

Map<String, dynamic> _canonicalNodes(Map<String, dynamic> json) {
  final planet = json['planet'];
  return {
    ...json,
    if (planet is String) 'planet': _nodeAliases[planet] ?? planet,
  };
}

const _nodeAliases = {'North Node': 'Rahu', 'South Node': 'Ketu'};

extension PratyantardashaResponseMapping on PratyantardashaResponse {
  List<ChartLifePeriod> toEntity() => vedicLifePeriodsFromJson([
    for (final item in pratyantardasas)
      {
        'planet': item.planet.wireValue,
        'startDate': item.startDate,
        'endDate': item.endDate,
        'meaning': item.meaning,
      },
  ]);
}
