import 'package:astara/l10n/app_localizations.dart';

/// Canonical Sanskrit identity with a localized symbolic meaning.
extension NakshatraDisplayX on String {
  /// Formats either astrology mode without changing the source identifier.
  String nakshatraDisplayName(AppLocalizations l10n) {
    final name = split(' (').first.trim().toLowerCase();
    return switch (name) {
      'ashwini' || 'the pioneer' => l10n.nakshatraAshwini,
      'bharani' || 'the creator' => l10n.nakshatraBharani,
      'krittika' || 'the purifier' => l10n.nakshatraKrittika,
      'rohini' || 'the fertile one' => l10n.nakshatraRohini,
      'mrigashira' || 'the seeker' => l10n.nakshatraMrigashira,
      'ardra' || 'the storm maker' => l10n.nakshatraArdra,
      'punarvasu' || 'the returner' => l10n.nakshatraPunarvasu,
      'pushya' || 'the nourisher' => l10n.nakshatraPushya,
      'ashlesha' || 'the serpent coil' => l10n.nakshatraAshlesha,
      'magha' || 'the throne' => l10n.nakshatraMagha,
      'purva phalguni' || 'the resting place' => l10n.nakshatraPurvaPhalguni,
      'uttara phalguni' || 'the gatherer' => l10n.nakshatraUttaraPhalguni,
      'hasta' || 'the open hand' => l10n.nakshatraHasta,
      'chitra' || 'the jewel' => l10n.nakshatraChitra,
      'swati' || 'the coral' => l10n.nakshatraSwati,
      'vishakha' || 'the weaver' => l10n.nakshatraVishakha,
      'anuradha' || 'the heart seeker' => l10n.nakshatraAnuradha,
      'jyeshtha' || 'the protector' => l10n.nakshatraJyeshtha,
      'mula' || 'the root' => l10n.nakshatraMula,
      'purva ashadha' || 'the invincible' => l10n.nakshatraPurvaAshadha,
      'uttara ashadha' || 'the summit' => l10n.nakshatraUttaraAshadha,
      'shravana' || 'the listener' => l10n.nakshatraShravana,
      'dhanishta' || 'the drummer' => l10n.nakshatraDhanishta,
      'shatabhisha' || 'the healer' => l10n.nakshatraShatabhisha,
      'purva bhadrapada' || 'the awakener' => l10n.purvaBhadrapadaNakshatra,
      'uttara bhadrapada' || 'the deep' => l10n.nakshatraUttaraBhadrapada,
      'revati' || 'the nurturer' => l10n.nakshatraRevati,
      _ => this,
    };
  }
}
