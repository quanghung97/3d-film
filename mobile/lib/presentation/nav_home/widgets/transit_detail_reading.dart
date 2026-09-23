import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Interpret only the facts the Home response actually carries. The feed has
/// no birth-chart houses or personal predictions, so this copy stays reflective.
extension TransitEventDetailReading on TransitEvent {
  String detailSummary(AppLocalizations l10n, AstrologyMode mode) =>
      _movement(l10n, mode);

  String detailInterpretation(AppLocalizations l10n, AstrologyMode mode) {
    final name = planet.displayNameForMode(l10n, mode);
    final signName = sign.displayName(l10n);
    final previous = fromPosition?.trim();
    final current = toPosition?.trim();
    final subdivision = division;
    final position = nakshatra.isNotEmpty ? nakshatra : signName;

    // The partner's `from`/`to` are positions, not timestamps or reliably
    // populated sign names. Only read them according to the actual event type.
    return switch ((mode, type)) {
      (_, TransitEventType.signChange) => _movement(l10n, mode),
      (_, TransitEventType.retrograde) =>
        l10n.transitDetailEventReadingRetrograde(name, signName),
      (_, TransitEventType.direct) => l10n.transitDetailEventReadingDirect(
        name,
        signName,
      ),
      (AstrologyMode.vedic, TransitEventType.nakshatraChange) =>
        _vedicNakshatraReading(
          l10n,
          name,
          signName,
          previous,
          position,
          subdivision,
        ),
      (AstrologyMode.vedic, TransitEventType.padaChange) => _vedicPadaReading(
        l10n,
        name,
        signName,
        previous,
        current,
        position,
      ),
      (AstrologyMode.western, TransitEventType.lunarMansionChange) =>
        _westernMansionReading(
          l10n,
          name,
          signName,
          previous,
          position,
          subdivision,
        ),
      (AstrologyMode.western, TransitEventType.quarterChange) =>
        _westernQuarterReading(
          l10n,
          name,
          signName,
          previous,
          current,
          position,
        ),
      // Unexpected event/mode combinations should not claim a move between
      // unreported nakshatras or mansions.
      _ => l10n.transitDetailEventReadingUnknown(name, signName),
    };
  }

  String _movement(AppLocalizations l10n, AstrologyMode mode) {
    final name = planet.displayNameForMode(l10n, mode);
    final signName = sign.displayName(l10n);
    final previous = fromPosition?.trim();
    final current = toPosition?.trim();
    final position = nakshatra.isNotEmpty ? nakshatra : signName;
    return switch ((mode, type)) {
      (_, TransitEventType.signChange) =>
        previous != null && previous.isNotEmpty
            ? l10n.transitDetailEventMovementSign(
                name,
                _localizedPreviousSign(previous, l10n),
                signName,
              )
            : l10n.transitDetailEventMovementSignUnknown(name, signName),
      (_, TransitEventType.retrograde) =>
        l10n.transitDetailEventMovementRetrograde(name, signName),
      (_, TransitEventType.direct) => l10n.transitDetailEventMovementDirect(
        name,
        signName,
      ),
      (AstrologyMode.vedic, TransitEventType.nakshatraChange) =>
        previous != null && previous.isNotEmpty
            ? l10n.transitDetailEventMovementVedicNakshatra(
                name,
                previous,
                position,
              )
            : l10n.transitDetailEventMovementVedicNakshatraUnknown(
                name,
                position,
              ),
      (AstrologyMode.vedic, TransitEventType.padaChange) => _divisionMovement(
        name,
        previous,
        current,
        position,
        division,
        both: l10n.transitDetailEventMovementVedicPada,
        entered: l10n.transitDetailEventMovementVedicPadaUnknown,
        unspecified: l10n.transitDetailEventMovementVedicPadaNoNumber,
      ),
      (AstrologyMode.western, TransitEventType.lunarMansionChange) =>
        previous != null && previous.isNotEmpty
            ? l10n.transitDetailEventMovementWesternLunarMansion(
                name,
                previous,
                position,
              )
            : l10n.transitDetailEventMovementWesternLunarMansionUnknown(
                name,
                position,
              ),
      (AstrologyMode.western, TransitEventType.quarterChange) =>
        _divisionMovement(
          name,
          previous,
          current,
          position,
          division,
          both: l10n.transitDetailEventMovementWesternQuarter,
          entered: l10n.transitDetailEventMovementWesternQuarterUnknown,
          unspecified: l10n.transitDetailEventMovementWesternQuarterNoNumber,
        ),
      _ => l10n.transitDetailEventMovementUnknown(name, signName),
    };
  }

  String _vedicNakshatraReading(
    AppLocalizations l10n,
    String name,
    String signName,
    String? previous,
    String position,
    int? subdivision,
  ) {
    final reading = previous != null && previous.isNotEmpty
        ? l10n.transitDetailEventReadingVedicNakshatra(
            name,
            previous,
            position,
            signName,
          )
        : l10n.transitDetailEventReadingVedicNakshatraUnknown(
            name,
            position,
            signName,
          );
    final rulerName = ruler?.displayNameForMode(l10n, AstrologyMode.vedic);
    final rulerSentence = rulerName != null && ruler != AstrologyPlanet.unknown
        ? l10n.transitDetailEventReadingVedicNakshatraRuler(position, rulerName)
        : null;
    final divisionSentence = subdivision != null
        ? l10n.transitDetailEventReadingVedicNakshatraPada(
            name,
            subdivision.toString(),
            position,
          )
        : null;
    return _joinSentences(reading, rulerSentence, divisionSentence);
  }

  String _westernMansionReading(
    AppLocalizations l10n,
    String name,
    String signName,
    String? previous,
    String position,
    int? subdivision,
  ) {
    final reading = previous != null && previous.isNotEmpty
        ? l10n.transitDetailEventReadingWesternLunarMansion(
            name,
            previous,
            position,
            signName,
          )
        : l10n.transitDetailEventReadingWesternLunarMansionUnknown(
            name,
            position,
            signName,
          );
    final rulerName = ruler?.displayNameForMode(l10n, AstrologyMode.western);
    final rulerSentence = rulerName != null && ruler != AstrologyPlanet.unknown
        ? l10n.transitDetailEventReadingWesternLunarMansionRuler(
            position,
            rulerName,
          )
        : null;
    final divisionSentence = subdivision != null
        ? l10n.transitDetailEventReadingWesternLunarMansionQuarter(
            name,
            subdivision.toString(),
            position,
          )
        : null;
    return _joinSentences(reading, rulerSentence, divisionSentence);
  }

  String _vedicPadaReading(
    AppLocalizations l10n,
    String name,
    String signName,
    String? previous,
    String? current,
    String position,
  ) {
    final oldDivision = _divisionNumber(previous);
    final newDivision = _divisionNumber(current) ?? division;
    return oldDivision != null && newDivision != null
        ? l10n.transitDetailEventReadingVedicPada(
            name,
            oldDivision.toString(),
            newDivision.toString(),
            position,
            signName,
          )
        : l10n.transitDetailEventReadingVedicPadaUnknown(
            name,
            position,
            signName,
          );
  }

  String _westernQuarterReading(
    AppLocalizations l10n,
    String name,
    String signName,
    String? previous,
    String? current,
    String position,
  ) {
    final oldDivision = _divisionNumber(previous);
    final newDivision = _divisionNumber(current) ?? division;
    return oldDivision != null && newDivision != null
        ? l10n.transitDetailEventReadingWesternQuarter(
            name,
            oldDivision.toString(),
            newDivision.toString(),
            position,
            signName,
          )
        : l10n.transitDetailEventReadingWesternQuarterUnknown(
            name,
            position,
            signName,
          );
  }
}

// The partner uses position strings such as "Pada 1" or "Quarter 2".
// Parse only these recognized division labels; never infer a prior number.
int? _divisionNumber(String? value) {
  if (value == null) return null;
  final match = RegExp(
    r'^(?:Pada|Quarter)\s+([1-4])$',
    caseSensitive: false,
  ).firstMatch(value.trim());
  return match == null ? null : int.parse(match.group(1)!);
}

String _divisionMovement(
  String planet,
  String? previous,
  String? current,
  String position,
  int? division, {
  required String Function(String, String, String, String) both,
  required String Function(String, String, String) entered,
  required String Function(String, String) unspecified,
}) {
  final from = _divisionNumber(previous);
  final to = _divisionNumber(current) ?? division;
  if (from != null && to != null) {
    return both(planet, from.toString(), to.toString(), position);
  }
  if (to != null) return entered(planet, to.toString(), position);
  return unspecified(planet, position);
}

String _joinSentences(String first, String? second, String? third) =>
    [first, ?second, ?third].join(' ');

String _localizedPreviousSign(String previous, AppLocalizations l10n) {
  for (final sign in ZodiacSign.values) {
    if (sign.name.toLowerCase() == previous.toLowerCase()) {
      return sign.displayName(l10n);
    }
  }
  return previous;
}

extension TransitAspectDetailReading on TransitAspect {
  String detailInterpretation(AppLocalizations l10n, AstrologyMode mode) {
    final casting = aspectingPlanet.displayNameForMode(l10n, mode);
    final receiving = aspectedPlanet.displayNameForMode(l10n, mode);
    final castingSign = aspectingSign.displayName(l10n);
    final receivingSign = aspectedSign.displayName(l10n);

    if (mode == AstrologyMode.vedic) {
      // Drishti is directional; Reverse metadata is not a negative reading.
      return l10n.transitDetailAspectReadingVedic(
        casting,
        castingSign,
        aspectHouse.toString(),
        receiving,
        receivingSign,
      );
    }

    // Display-only Drishti-to-Western mapping, NOT a longitude calculation.
    final equivalent = switch (westernEquivalentAspectType) {
      WesternEquivalentAspectType.conjunction =>
        l10n.transitDetailAspectTypeConjunction,
      WesternEquivalentAspectType.sextile =>
        l10n.transitDetailAspectTypeSextile,
      WesternEquivalentAspectType.square => l10n.transitDetailAspectTypeSquare,
      WesternEquivalentAspectType.trine => l10n.transitDetailAspectTypeTrine,
      WesternEquivalentAspectType.opposition =>
        l10n.transitDetailAspectTypeOpposition,
      WesternEquivalentAspectType.quincunx =>
        l10n.transitDetailAspectTypeQuincunx,
      WesternEquivalentAspectType.unknown =>
        l10n.transitDetailAspectTypeUnknown,
    };
    return l10n.transitDetailAspectReadingWestern(
      casting,
      castingSign,
      receiving,
      receivingSign,
      equivalent,
    );
  }
}
