import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Localized names for the astrology value sets.
///
/// Each accessor takes the caller's [AppLocalizations] so the consuming
/// widget's own context registers the locale dependency, matching
/// `subscription_display.dart`.
///
/// Planet and sign labels may use different vocabularies by astrology mode;
/// each accessor receives the mode explicitly so copy cannot drift from the
/// calculation that produced the fact.
extension AstrologyPlanetX on AstrologyPlanet {
  /// This body's localized name in the requested astrology vocabulary.
  String displayName(AppLocalizations l10n, {required AstrologyMode mode}) =>
      switch ((mode, this)) {
        (AstrologyMode.western, AstrologyPlanet.rahu) =>
          l10n.transitDetailWesternNorthNode,
        (AstrologyMode.western, AstrologyPlanet.ketu) =>
          l10n.transitDetailWesternSouthNode,
        _ => switch (this) {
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
        },
      };
}

extension ZodiacSignX on ZodiacSign {
  /// Shared artwork for the twelve signs; unknown values have no glyph.
  SvgGenImage? get iconAsset => switch (this) {
    ZodiacSign.aries => Assets.icons.zodiac.aries,
    ZodiacSign.taurus => Assets.icons.zodiac.taurus,
    ZodiacSign.gemini => Assets.icons.zodiac.gemini,
    ZodiacSign.cancer => Assets.icons.zodiac.cancer,
    ZodiacSign.leo => Assets.icons.zodiac.leo,
    ZodiacSign.virgo => Assets.icons.zodiac.virgo,
    ZodiacSign.libra => Assets.icons.zodiac.libra,
    ZodiacSign.scorpio => Assets.icons.zodiac.scorpio,
    ZodiacSign.sagittarius => Assets.icons.zodiac.sagittarius,
    ZodiacSign.capricorn => Assets.icons.zodiac.capricorn,
    ZodiacSign.aquarius => Assets.icons.zodiac.aquarius,
    ZodiacSign.pisces => Assets.icons.zodiac.pisces,
    ZodiacSign.unknown || ZodiacSign.purvaBhadrapadaNakshatra => null,
  };

  /// This sign's name in the caller's locale.
  String displayName(AppLocalizations l10n, {required AstrologyMode mode}) =>
      switch (mode) {
        AstrologyMode.western => switch (this) {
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
          ZodiacSign.purvaBhadrapadaNakshatra => l10n.zodiacSignUnknown,
        },

        AstrologyMode.vedic => switch (this) {
          ZodiacSign.aries => l10n.vedicZodiacSignMesha,
          ZodiacSign.taurus => l10n.vedicZodiacSignVrishabha,
          ZodiacSign.gemini => l10n.vedicZodiacSignMithuna,
          ZodiacSign.cancer => l10n.vedicZodiacSignKarka,
          ZodiacSign.leo => l10n.vedicZodiacSignSimha,
          ZodiacSign.virgo => l10n.vedicZodiacSignKanya,
          ZodiacSign.libra => l10n.vedicZodiacSignTula,
          ZodiacSign.scorpio => l10n.vedicZodiacSignVrishchika,
          ZodiacSign.sagittarius => l10n.vedicZodiacSignDhanu,
          ZodiacSign.capricorn => l10n.vedicZodiacSignMakara,
          ZodiacSign.aquarius => l10n.vedicZodiacSignKumbha,
          ZodiacSign.pisces => l10n.vedicZodiacSignMeena,
          ZodiacSign.unknown => l10n.vedicZodiacSignUnknown,
          ZodiacSign.purvaBhadrapadaNakshatra => l10n.purvaBhadrapadaNakshatra,
        },
      };
}

/// Nullable sign display for optional chart fields.
extension NullableZodiacSignX on ZodiacSign? {
  /// Returns no label for absent or unknown signs.
  String? displayNameOrNull(
    AppLocalizations l10n, {
    required AstrologyMode mode,
  }) => switch (this) {
    null || ZodiacSign.unknown => null,
    final sign => sign.displayName(l10n, mode: mode),
  };
}
