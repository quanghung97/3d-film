import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Localized names for the astrology value sets.
///
/// Each accessor takes the caller's [AppLocalizations] so the consuming
/// widget's own context registers the locale dependency, matching
/// `subscription_display.dart`.
///
/// Planet and sign names are astronomy, not mode-specific terminology, so both
/// astrology modes share one set of names; only the surrounding phrasing
/// differs per mode.
extension AstrologyPlanetX on AstrologyPlanet {
  /// Western vocabulary uses the lunar node names; Vedic retains Rahu/Ketu.
  String displayNameForMode(AppLocalizations l10n, AstrologyMode mode) =>
      switch ((mode, this)) {
        (AstrologyMode.western, AstrologyPlanet.rahu) =>
          l10n.transitDetailWesternNorthNode,
        (AstrologyMode.western, AstrologyPlanet.ketu) =>
          l10n.transitDetailWesternSouthNode,
        _ => displayName(l10n),
      };

  /// This body's name in the caller's locale.
  String displayName(AppLocalizations l10n) => switch (this) {
    AstrologyPlanet.sun => l10n.astrologyPlanetSun,
    AstrologyPlanet.moon => l10n.astrologyPlanetMoon,
    AstrologyPlanet.mercury => l10n.astrologyPlanetMercury,
    AstrologyPlanet.venus => l10n.astrologyPlanetVenus,
    AstrologyPlanet.mars => l10n.astrologyPlanetMars,
    AstrologyPlanet.jupiter => l10n.astrologyPlanetJupiter,
    AstrologyPlanet.saturn => l10n.astrologyPlanetSaturn,
    AstrologyPlanet.rahu => l10n.astrologyPlanetRahu,
    AstrologyPlanet.ketu => l10n.astrologyPlanetKetu,
    AstrologyPlanet.uranus => l10n.astrologyPlanetUranus,
    AstrologyPlanet.neptune => l10n.astrologyPlanetNeptune,
    AstrologyPlanet.pluto => l10n.astrologyPlanetPluto,
    AstrologyPlanet.unknown => l10n.astrologyPlanetUnknown,
  };
}

extension ZodiacSignX on ZodiacSign {
  /// This sign's name in the caller's locale.
  String displayName(AppLocalizations l10n) => switch (this) {
    ZodiacSign.aries => l10n.zodiacSignAries,
    ZodiacSign.taurus => l10n.zodiacSignTaurus,
    ZodiacSign.gemini => l10n.zodiacSignGemini,
    ZodiacSign.cancer => l10n.zodiacSignCancer,
    ZodiacSign.leo => l10n.zodiacSignLeo,
    ZodiacSign.virgo => l10n.zodiacSignVirgo,
    ZodiacSign.libra => l10n.zodiacSignLibra,
    ZodiacSign.scorpio => l10n.zodiacSignScorpio,
    ZodiacSign.sagittarius => l10n.zodiacSignSagittarius,
    ZodiacSign.capricorn => l10n.zodiacSignCapricorn,
    ZodiacSign.aquarius => l10n.zodiacSignAquarius,
    ZodiacSign.pisces => l10n.zodiacSignPisces,
    ZodiacSign.unknown => l10n.zodiacSignUnknown,
  };
}
