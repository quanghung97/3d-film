import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';

extension TransitWhyDisplayX on TransitWhy {
  /// Periods with their natal houses, also available on match-only responses.
  List<TransitDashaPeriod> get periodsForDisplay {
    if (dashaPeriods.isNotEmpty) return dashaPeriods;
    final periods = <(TransitDashaTier, AstrologyPlanet), TransitDashaPeriod>{};
    for (final match in matches) {
      periods.putIfAbsent(
        (match.tier, match.lord),
        () => TransitDashaPeriod(
          tier: match.tier,
          lord: match.lord,
          governedHouses: match.governedHouses,
          occupiedHouse: match.occupiedHouse,
        ),
      );
    }
    return periods.values.toList(growable: false);
  }
}

extension TransitDashaPeriodDisplayX on TransitDashaPeriod {
  String description(AppLocalizations l10n, AstrologyMode mode) => [
    l10n.homeTransitChartPeriod(
      l10n.homeTransitChartTier(mode.wireValue, tier.wireValue),
      lord.displayName(l10n, mode: mode),
    ),
    if (governedHouses.isNotEmpty)
      l10n.homeTransitChartGovernedHouses(
        governedHouses.length,
        governedHouses.join(', '),
      ),
    if (occupiedHouse case final house?) l10n.homeTransitChartNatalHouse(house),
  ].join(' · ');
}

extension TransitWhyMatchDisplayX on TransitWhyMatch {
  String description(AppLocalizations l10n, AstrologyMode mode) =>
      l10n.homeTransitChartMatch(
        relation.wireValue,
        lord.displayName(l10n, mode: mode),
        l10n.homeTransitChartTier(mode.wireValue, tier.wireValue).toLowerCase(),
        planet.displayName(l10n, mode: mode),
        sign.displayName(l10n, mode: mode),
        house,
      );
}
