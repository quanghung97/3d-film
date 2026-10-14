import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_options.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/l10n/app_localizations.dart';

extension LifeMapHouseDetailDisplayX on LifeMapHouseDetail {
  String title(AppLocalizations l10n) => name?.trim().isNotEmpty == true
      ? name!
      : number == null
      ? l10n.houseDetailUnknownHouse
      : l10n.lifeMapHouseNumber(number!);

  String signLabel(AppLocalizations l10n) =>
      sign.displayNameOrNull(l10n, mode: mode) ??
      l10n.lifeMapChartValueUnavailable;

  String planetDegree(PartnerChartPlanet planet, AppLocalizations l10n) =>
      planet.degree ?? l10n.lifeMapChartValueUnavailable;

  String planetSign(PartnerChartPlanet planet, AppLocalizations l10n) =>
      planet.sign.displayNameOrNull(l10n, mode: mode) ??
      l10n.lifeMapChartValueUnavailable;

  String planetMotion(PartnerChartPlanet planet, AppLocalizations l10n) =>
      switch (planet.motion) {
        PartnerChartPlanetMotion.direct => l10n.houseDetailDirect,
        PartnerChartPlanetMotion.retrograde => l10n.houseDetailRetrograde,
        null => l10n.lifeMapChartValueUnavailable,
      };
}
