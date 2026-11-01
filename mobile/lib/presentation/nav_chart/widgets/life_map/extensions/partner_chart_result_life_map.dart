import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/common/display/nakshatra_display.dart';
import 'package:astara/common/display/astrology_house_display.dart';
import 'package:astara/domain/astrology/entities/astrology_house.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/life_map_house_detail.dart';
import 'package:astara/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:astara/domain/astrology/entities/partner_chart_result.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_chart/widgets/life_map/models/life_map_house_row_data.dart';
import 'package:astara/presentation/nav_chart/widgets/life_map/models/life_map_planet_row_data.dart';

/// Maps a typed chart result to the rows consumed by the Life Map table.
extension PartnerChartResultLifeMapX on PartnerChartResult {
  List<LifeMapHouseRowData> lifeMapHouseRows(AppLocalizations l10n) {
    final mode = this.mode;
    final rows = switch (this) {
      VedicPartnerChartResult(:final houses) => [
        for (final (sourceIndex, house)
            in (houses ?? const <VedicPartnerChartHouse>[]).indexed)
          LifeMapHouseRowData(
            sourceIndex: sourceIndex,
            number: house.house,
            title:
                house.sanskrit ??
                house.sign.displayNameOrNull(l10n, mode: mode),
            meaning: AstrologyHouse.fromNumber(house.house).displayName(l10n),
            sign: house.sign,
            signLabel: house.sign.displayNameOrNull(l10n, mode: mode),
            detail: LifeMapHouseDetail(
              mode: mode,
              number: house.house,
              sign: house.sign,
              meaning: house.meaning,
              planets: house.planets == null
                  ? null
                  : List<PartnerChartPlanet>.unmodifiable(house.planets!),
            ),
          ),
      ],
      WesternPartnerChartResult(:final houses) => [
        for (final (sourceIndex, house)
            in (houses ?? const <WesternPartnerChartHouse>[]).indexed)
          LifeMapHouseRowData(
            sourceIndex: sourceIndex,
            number: house.house,
            title: house.sign.displayNameOrNull(l10n, mode: mode),
            meaning: AstrologyHouse.fromNumber(house.house).displayName(l10n),
            sign: house.sign,
            signLabel: house.sign.displayNameOrNull(l10n, mode: mode),
            detail: LifeMapHouseDetail(
              mode: mode,
              number: house.house,
              sign: house.sign,
              meaning: house.meaning,
              planets: house.planets == null
                  ? null
                  : List<PartnerChartPlanet>.unmodifiable(house.planets!),
            ),
          ),
      ],
    };

    rows.sort((left, right) => (left.number ?? 0).compareTo(right.number ?? 0));
    return rows;
  }

  /// Flattens the houses' occupants into the classic nine, in display order.
  ///
  /// Bodies outside the nine, or with no identity, are dropped; any missing
  /// value renders as an em dash rather than a guess.
  List<LifeMapPlanetRowData> lifeMapPlanetRows(AppLocalizations l10n) {
    final mode = this.mode;
    final unavailable = l10n.lifeMapChartValueUnavailable;
    final placed = <(int?, PartnerChartPlanet)>[
      ...switch (this) {
        VedicPartnerChartResult(:final houses) => [
          for (final house in houses ?? const <VedicPartnerChartHouse>[])
            for (final planet in house.planets ?? const <PartnerChartPlanet>[])
              (house.house, planet),
        ],
        WesternPartnerChartResult(:final houses) => [
          for (final house in houses ?? const <WesternPartnerChartHouse>[])
            for (final planet in house.planets ?? const <PartnerChartPlanet>[])
              (house.house, planet),
        ],
      },
    ];

    String mansion(PartnerChartPlanet planet) => switch (planet) {
      VedicPartnerChartPlanet(:final nakshatra, :final pada) =>
        nakshatra == null
            ? unavailable
            : l10n.chartLifeMapNakshatra(
                nakshatra.nakshatraDisplayName(l10n),
                pada?.toString() ?? unavailable,
              ),
      WesternPartnerChartPlanet(:final lunarMansion, :final mansionQuarter) =>
        lunarMansion == null
            ? unavailable
            : l10n.chartLifeMapLunarMansion(
                lunarMansion.nakshatraDisplayName(l10n),
                mansionQuarter?.toString() ?? unavailable,
              ),
      _ => unavailable,
    };

    final rows = <LifeMapPlanetRowData>[];
    for (final body in _lifeMapPlanetOrder) {
      for (final (house, planet) in placed) {
        if (planet.planet != body) continue;
        rows.add(
          LifeMapPlanetRowData(
            planet: body,
            name: body.displayName(l10n, mode: mode),
            position: l10n.chartLifeMapPlanetPosition(
              planet.sign.displayNameOrNull(l10n, mode: mode) ?? unavailable,
              planet.degree ?? unavailable,
              house == null ? unavailable : l10n.lifeMapHouseNumber(house),
            ),
            mansion: mansion(planet),
            detail: LifeMapPlanetDetail(
              mode: mode,
              house: house,
              planet: planet,
            ),
          ),
        );
        break;
      }
    }
    return rows;
  }
}

const _lifeMapPlanetOrder = [
  AstrologyPlanet.sun,
  AstrologyPlanet.moon,
  AstrologyPlanet.mercury,
  AstrologyPlanet.venus,
  AstrologyPlanet.mars,
  AstrologyPlanet.jupiter,
  AstrologyPlanet.saturn,
  AstrologyPlanet.rahu,
  AstrologyPlanet.ketu,
];
