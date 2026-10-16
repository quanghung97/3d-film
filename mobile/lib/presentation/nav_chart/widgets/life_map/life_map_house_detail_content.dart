import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/gen/assets.gen.dart';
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

/// Gradient sign artwork used by both Life Map surfaces (Figma `1692:13040`).
extension LifeMapZodiacArtX on ZodiacSign {
  SvgGenImage? get lifeMapIconAsset => switch (this) {
    ZodiacSign.aries => Assets.icons.zodiac.lifemap.aries,
    ZodiacSign.taurus => Assets.icons.zodiac.lifemap.taurus,
    ZodiacSign.gemini => Assets.icons.zodiac.lifemap.gemini,
    ZodiacSign.cancer => Assets.icons.zodiac.lifemap.cancer,
    ZodiacSign.leo => Assets.icons.zodiac.lifemap.leo,
    ZodiacSign.virgo => Assets.icons.zodiac.lifemap.virgo,
    ZodiacSign.libra => Assets.icons.zodiac.lifemap.libra,
    ZodiacSign.scorpio => Assets.icons.zodiac.lifemap.scorpio,
    ZodiacSign.sagittarius => Assets.icons.zodiac.lifemap.sagittarius,
    ZodiacSign.capricorn => Assets.icons.zodiac.lifemap.capricorn,
    ZodiacSign.aquarius => Assets.icons.zodiac.lifemap.aquarius,
    ZodiacSign.pisces => Assets.icons.zodiac.lifemap.pisces,
    ZodiacSign.unknown || ZodiacSign.purvaBhadrapadaNakshatra => null,
  };
}
