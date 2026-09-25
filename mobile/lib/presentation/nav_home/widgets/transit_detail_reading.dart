import 'dart:ui';

import 'package:lifelight/domain/astrology/entities/astrology_display.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

/// Builds deterministic, reflective copy only from facts carried by the
/// transit response.
///
/// Important:
/// - No natal houses or personal outcomes are inferred.
/// - An unknown partner event type is never exposed to the user.
/// - We may recover a display event type only when the structured data gives
///   us a sufficiently strong signal.
/// - Vedic-only subdivision data is not surfaced in Western mode.
extension TransitEventDetailReading on TransitEvent {
  String detailSummary(AppLocalizations l10n, AstrologyMode mode) {
    return _movement(l10n, mode);
  }

  String detailInterpretation(AppLocalizations l10n, AstrologyMode mode) {
    final name = planet.displayName(l10n, mode: mode);
    final signName = sign.displayName(l10n, mode: mode);
    final focus = planet._focus(l10n);

    final previous = _trimToNull(fromPosition);
    final current = _trimToNull(toPosition);
    final position = nakshatra.trim();

    final effectiveType = _effectiveDisplayType(mode);

    final primaryReading = switch ((mode, effectiveType)) {
      (AstrologyMode.western, TransitEventType.signChange) =>
        l10n.transitDetailEventReadingWesternSignChange(name, signName, focus),

      (AstrologyMode.vedic, TransitEventType.signChange) =>
        l10n.transitDetailEventReadingVedicSignChange(name, signName, focus),

      (AstrologyMode.western, TransitEventType.retrograde) =>
        l10n.transitDetailEventReadingWesternRetrograde(name, signName, focus),

      (AstrologyMode.vedic, TransitEventType.retrograde) =>
        l10n.transitDetailEventReadingVedicRetrograde(name, signName, focus),

      (AstrologyMode.western, TransitEventType.direct) =>
        l10n.transitDetailEventReadingWesternDirect(name, signName, focus),

      (AstrologyMode.vedic, TransitEventType.direct) =>
        l10n.transitDetailEventReadingVedicDirect(name, signName, focus),

      (
        AstrologyMode.western,
        TransitEventType.nakshatraChange ||
            TransitEventType.lunarMansionChange ||
            TransitEventType.padaChange ||
            TransitEventType.quarterChange,
      ) =>
        l10n.transitDetailEventReadingWesternWithinSign(name, signName, focus),

      (AstrologyMode.vedic, TransitEventType.nakshatraChange) =>
        position.isEmpty
            ? l10n.transitDetailEventReadingUnknown(name, signName, focus)
            : _vedicNakshatraReading(
                l10n: l10n,
                name: name,
                signName: signName,
                focus: focus,
                previous: previous,
                position: position,
              ),

      (AstrologyMode.vedic, TransitEventType.padaChange) =>
        position.isEmpty
            ? l10n.transitDetailEventReadingUnknown(name, signName, focus)
            : _vedicPadaReading(
                l10n: l10n,
                name: name,
                signName: signName,
                focus: focus,
                previous: previous,
                current: current,
                position: position,
              ),

      _ => l10n.transitDetailEventReadingUnknown(name, signName, focus),
    };

    final context = _additionalContext(
      l10n: l10n,
      mode: mode,
      effectiveType: effectiveType,
      name: name,
      focus: focus,
      previous: previous,
      current: current,
      position: position,
    );

    return _joinParts([primaryReading, ...context]);
  }

  String detailGuidance(AppLocalizations l10n, AstrologyMode mode) {
    final effectiveType = _effectiveDisplayType(mode);
    final focus = planet._focus(l10n);

    return switch ((mode, effectiveType)) {
      (_, TransitEventType.signChange) => l10n.transitDetailEventGuidance,

      (_, TransitEventType.retrograde) =>
        l10n.transitDetailEventGuidanceRetrograde,

      (_, TransitEventType.direct) => l10n.transitDetailEventGuidanceDirect,

      (
        AstrologyMode.western,
        TransitEventType.nakshatraChange ||
            TransitEventType.lunarMansionChange ||
            TransitEventType.padaChange ||
            TransitEventType.quarterChange,
      ) =>
        l10n.transitDetailEventGuidanceWesternWithinSign,

      (AstrologyMode.vedic, TransitEventType.nakshatraChange) =>
        l10n.transitDetailEventGuidanceVedicNakshatra,

      (AstrologyMode.vedic, TransitEventType.padaChange) =>
        l10n.transitDetailEventGuidanceVedicPada,

      _ => l10n.transitDetailEventGuidanceUnknown(focus),
    };
  }

  String _movement(AppLocalizations l10n, AstrologyMode mode) {
    final name = planet.displayName(l10n, mode: mode);
    final signName = sign.displayName(l10n, mode: mode);

    final previous = _trimToNull(fromPosition);
    final current = _trimToNull(toPosition);
    final position = nakshatra.trim();

    final effectiveType = _effectiveDisplayType(mode);

    return switch ((mode, effectiveType)) {
      (_, TransitEventType.signChange) => _signMovement(
        l10n: l10n,
        name: name,
        signName: signName,
        previous: previous,
        current: current,
        mode: mode,
      ),

      (
        AstrologyMode.western,
        TransitEventType.nakshatraChange ||
            TransitEventType.lunarMansionChange ||
            TransitEventType.padaChange ||
            TransitEventType.quarterChange,
      ) =>
        l10n.transitDetailEventMovementWesternWithinSign(name, signName),

      (_, TransitEventType.retrograde) =>
        l10n.transitDetailEventMovementRetrograde(name, signName),

      (_, TransitEventType.direct) => l10n.transitDetailEventMovementDirect(
        name,
        signName,
      ),

      (AstrologyMode.vedic, TransitEventType.nakshatraChange) =>
        position.isEmpty
            ? l10n.transitDetailEventMovementUnknown(name, signName)
            : previous != null
            ? l10n.transitDetailEventMovementVedicNakshatra(
                name,
                previous,
                position,
              )
            : l10n.transitDetailEventMovementVedicNakshatraUnknown(
                name,
                position,
              ),

      (AstrologyMode.vedic, TransitEventType.padaChange) =>
        position.isEmpty
            ? l10n.transitDetailEventMovementUnknown(name, signName)
            : _divisionMovement(
                planet: name,
                previous: previous,
                current: current,
                position: position,
                division: division,
                both: l10n.transitDetailEventMovementVedicPada,
                entered: l10n.transitDetailEventMovementVedicPadaUnknown,
                unspecified: l10n.transitDetailEventMovementVedicPadaNoNumber,
              ),

      _ => l10n.transitDetailEventMovementUnknown(name, signName),
    };
  }

  /// The backend enum is authoritative when recognised.
  ///
  /// For `unknown`, presentation may recover the event type only when the
  /// payload itself carries a strong, internally consistent signal.
  TransitEventType _effectiveDisplayType(AstrologyMode mode) {
    if (type != TransitEventType.unknown) {
      return type;
    }

    final previous = _trimToNull(fromPosition);
    final current = _trimToNull(toPosition);

    //
    // 1. Zodiac sign transition.
    //
    // Example:
    // fromPosition = Virgo
    // toPosition   = Libra
    // sign         = Libra
    //
    // We require the destination position to match the entity's current sign
    // before treating the unknown event as a sign change.
    //
    final previousSign = _tryParseZodiacSign(previous);
    final currentSign = _tryParseZodiacSign(current);

    if (previousSign != null &&
        currentSign != null &&
        previousSign != currentSign &&
        currentSign == sign) {
      return TransitEventType.signChange;
    }

    //
    // 2. Explicit Pada / Quarter position transition.
    //
    // Do not infer from `division` alone: division may simply describe the
    // current position of another event such as a sign change.
    //
    final currentDivision = _divisionNumber(current);

    if (currentDivision != null &&
        (division == null || division == currentDivision)) {
      return mode == AstrologyMode.vedic
          ? TransitEventType.padaChange
          : TransitEventType.quarterChange;
    }

    //
    // 3. Explicit nakshatra / lunar-mansion transition.
    //
    // Only recover this when `toPosition` exactly matches the current
    // nakshatra value carried by the entity.
    //
    if (nakshatra.trim().isNotEmpty &&
        previous != null &&
        current != null &&
        !_equalsIgnoreCase(previous, current) &&
        _equalsIgnoreCase(current, nakshatra.trim())) {
      return mode == AstrologyMode.vedic
          ? TransitEventType.nakshatraChange
          : TransitEventType.lunarMansionChange;
    }

    return TransitEventType.unknown;
  }

  String _signMovement({
    required AppLocalizations l10n,
    required AstrologyMode mode,
    required String name,
    required String signName,
    required String? previous,
    required String? current,
  }) {
    final previousSign = _tryParseZodiacSign(previous);
    final currentSign = _tryParseZodiacSign(current);

    final fromName = previousSign?.displayName(l10n, mode: mode);
    final toName = currentSign?.displayName(l10n, mode: mode) ?? signName;

    if (fromName != null) {
      return l10n.transitDetailEventMovementSign(name, fromName, toName);
    }

    return l10n.transitDetailEventMovementSignUnknown(name, toName);
  }

  String _vedicNakshatraReading({
    required AppLocalizations l10n,
    required String name,
    required String signName,
    required String focus,
    required String? previous,
    required String position,
  }) {
    if (previous != null && !_equalsIgnoreCase(previous, position)) {
      return l10n.transitDetailEventReadingVedicNakshatra(
        name,
        previous,
        position,
        signName,
        focus,
      );
    }

    return l10n.transitDetailEventReadingVedicNakshatraUnknown(
      name,
      position,
      signName,
      focus,
    );
  }

  String _vedicPadaReading({
    required AppLocalizations l10n,
    required String name,
    required String signName,
    required String focus,
    required String? previous,
    required String? current,
    required String position,
  }) {
    final oldDivision = _divisionNumber(previous);
    final newDivision = _divisionNumber(current) ?? division;

    if (oldDivision != null &&
        newDivision != null &&
        oldDivision != newDivision) {
      return l10n.transitDetailEventReadingVedicPada(
        name,
        oldDivision.toString(),
        newDivision.toString(),
        position,
        signName,
        focus,
      );
    }

    return l10n.transitDetailEventReadingVedicPadaUnknown(
      name,
      position,
      signName,
      focus,
    );
  }

  /// Adds facts that are present on the entity but are not already expressed
  /// by the primary event sentence.
  ///
  /// This prevents a rich payload from degrading into a generic
  /// "unknown event" reading.
  List<String> _additionalContext({
    required AppLocalizations l10n,
    required AstrologyMode mode,
    required TransitEventType effectiveType,
    required String name,
    required String focus,
    required String? previous,
    required String? current,
    required String position,
  }) {
    final parts = <String>[];

    final isVedicNakshatraChange =
        mode == AstrologyMode.vedic &&
        effectiveType == TransitEventType.nakshatraChange;

    final isVedicPadaChange =
        mode == AstrologyMode.vedic &&
        effectiveType == TransitEventType.padaChange;

    final transitionAlreadyExplained =
        effectiveType == TransitEventType.signChange ||
        isVedicNakshatraChange ||
        isVedicPadaChange;

    //
    // Generic from -> to context.
    //
    // Use this mainly for unknown / non-position-specific event types.
    // Known sign/nakshatra/pada changes already describe their transition.
    //
    if (!transitionAlreadyExplained &&
        previous != null &&
        current != null &&
        !_equalsIgnoreCase(previous, current)) {
      parts.add(
        l10n.transitDetailEventContextTransition(
          name,
          _localizedPosition(previous, l10n, mode),
          _localizedPosition(current, l10n, mode),
        ),
      );
    }

    //
    // Nakshatra / ruler / Pada are Vedic concepts.
    //
    // The Western ARB intentionally renders subdivision events as movement
    // within the sign rather than exposing Vedic subdivision terminology.
    //
    if (mode != AstrologyMode.vedic || position.isEmpty) {
      return parts;
    }

    //
    // For a sign change, retrograde, direct or unknown event, the primary
    // sentence has not yet explained the current nakshatra.
    //
    if (!isVedicNakshatraChange && !isVedicPadaChange) {
      parts.add(l10n.transitDetailEventContextNakshatra(name, position, focus));
    }

    //
    // Ruler context.
    //
    final rulerValue = ruler;

    if (rulerValue != null && rulerValue != AstrologyPlanet.unknown) {
      final rulerName = rulerValue.displayName(l10n, mode: AstrologyMode.vedic);

      if (isVedicNakshatraChange) {
        parts.add(
          l10n.transitDetailEventReadingVedicNakshatraRuler(
            position,
            rulerName,
          ),
        );
      } else {
        parts.add(
          l10n.transitDetailEventContextNakshatraRuler(
            position,
            rulerName,
            name,
          ),
        );
      }
    }

    //
    // Current Pada context.
    //
    // A Pada-change primary reading already contains the old/new Pada, so
    // appending another Pada sentence would only repeat the same fact.
    //
    if (division != null && !isVedicPadaChange) {
      if (isVedicNakshatraChange) {
        parts.add(
          l10n.transitDetailEventReadingVedicNakshatraPada(
            name,
            division.toString(),
            position,
          ),
        );
      } else {
        parts.add(
          l10n.transitDetailEventContextPada(
            name,
            division.toString(),
            position,
          ),
        );
      }
    }

    return parts;
  }
}

extension on AstrologyPlanet {
  String _focus(AppLocalizations l10n) => switch (this) {
    AstrologyPlanet.sun => l10n.transitDetailFocusSun,
    AstrologyPlanet.moon => l10n.transitDetailFocusMoon,
    AstrologyPlanet.mercury => l10n.transitDetailFocusMercury,
    AstrologyPlanet.venus => l10n.transitDetailFocusVenus,
    AstrologyPlanet.mars => l10n.transitDetailFocusMars,
    AstrologyPlanet.jupiter => l10n.transitDetailFocusJupiter,
    AstrologyPlanet.saturn => l10n.transitDetailFocusSaturn,
    AstrologyPlanet.rahu => l10n.transitDetailFocusRahu,
    AstrologyPlanet.ketu => l10n.transitDetailFocusKetu,
    AstrologyPlanet.uranus => l10n.transitDetailFocusUranus,
    AstrologyPlanet.neptune => l10n.transitDetailFocusNeptune,
    AstrologyPlanet.pluto => l10n.transitDetailFocusPluto,
    AstrologyPlanet.unknown => l10n.transitDetailFocusUnknown,
  };
}

/// Parses only explicit subdivision labels carried by the partner.
///
/// Examples:
/// - Pada 1
/// - Pada 4
/// - Quarter 2
///
/// Never infer a previous subdivision from the current `division` field.
int? _divisionNumber(String? value) {
  if (value == null) {
    return null;
  }

  final match = RegExp(
    r'^(?:Pada|Quarter)\s+([1-4])$',
    caseSensitive: false,
  ).firstMatch(value.trim());

  return match == null ? null : int.parse(match.group(1)!);
}

String _divisionMovement({
  required String planet,
  required String? previous,
  required String? current,
  required String position,
  required int? division,
  required String Function(String, String, String, String) both,
  required String Function(String, String, String) entered,
  required String Function(String, String) unspecified,
}) {
  final from = _divisionNumber(previous);
  final to = _divisionNumber(current) ?? division;

  if (from != null && to != null && from != to) {
    return both(planet, from.toString(), to.toString(), position);
  }

  if (to != null) {
    return entered(planet, to.toString(), position);
  }

  return unspecified(planet, position);
}

String _joinParts(Iterable<String?> values) {
  return values
      .whereType<String>()
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .join(' ');
}

String? _trimToNull(String? value) {
  final trimmed = value?.trim();

  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }

  return trimmed;
}

bool _equalsIgnoreCase(String first, String second) {
  return first.trim().toLowerCase() == second.trim().toLowerCase();
}

ZodiacSign? _tryParseZodiacSign(String? value) {
  final normalized = value?.trim().toLowerCase();

  if (normalized == null || normalized.isEmpty) {
    return null;
  }

  for (final sign in ZodiacSign.values) {
    if (sign.name.toLowerCase() == normalized) {
      return sign;
    }
  }

  return null;
}

/// Localizes partner position strings when they are actually zodiac signs.
///
/// Other structured values such as nakshatra names, "Pada 2", etc. are kept
/// exactly as supplied by the partner.
String _localizedPosition(
  String value,
  AppLocalizations l10n,
  AstrologyMode mode,
) {
  final sign = _tryParseZodiacSign(value);

  if (sign != null) {
    return sign.displayName(l10n, mode: mode);
  }

  return value.trim();
}

extension TransitAspectDetailReading on TransitAspect {
  String detailInterpretation(
    AppLocalizations l10n,
    AstrologyMode mode, {
    required Locale locale,
  }) {
    final casting = aspectingPlanet.displayName(l10n, mode: mode);

    final receiving = aspectedPlanet.displayName(l10n, mode: mode);

    final castingSign = aspectingSign.displayName(l10n, mode: mode);
    final receivingSign = aspectedSign.displayName(l10n, mode: mode);

    //
    // Relationship-specific deterministic interpretation.
    //
    if (aspectingPlanet == AstrologyPlanet.jupiter &&
        aspectedPlanet == AstrologyPlanet.moon &&
        aspectHouse == 9) {
      return mode == AstrologyMode.vedic
          ? l10n.transitDetailAspectReadingVedicJupiterMoon(
              casting,
              castingSign,
              receiving,
              receivingSign,
            )
          : l10n.transitDetailAspectReadingWesternJupiterMoon(
              casting,
              castingSign,
              receiving,
              receivingSign,
            );
    }

    if (mode == AstrologyMode.vedic) {
      //
      // Drishti is directional:
      //
      // aspecting planet -> aspected planet
      //
      // The receiving planet is therefore not interchangeable with the
      // casting planet.
      //
      return _joinParts([
        l10n.transitDetailAspectReadingVedic(
          casting,
          castingSign,
          aspectHouse.toLocalizedOrdinal(locale: locale),
          receiving,
          receivingSign,
        ),
        l10n.transitDetailAspectSubjects(
          aspectingPlanet._focus(l10n),
          aspectedPlanet._focus(l10n),
        ),
      ]);
    }

    //
    // This is a display-level Drishti -> Western-equivalent mapping.
    //
    // It must NOT be treated here as a Western longitude-based aspect
    // calculation.
    //
    final equivalent = switch (westernEquivalentAspectType) {
      WesternEquivalentAspectType.conjunction =>
        l10n.transitDetailAspectReadingWesternConjunction,

      WesternEquivalentAspectType.sextile =>
        l10n.transitDetailAspectReadingWesternSextile,

      WesternEquivalentAspectType.square =>
        l10n.transitDetailAspectReadingWesternSquare,

      WesternEquivalentAspectType.trine =>
        l10n.transitDetailAspectReadingWesternTrine,

      WesternEquivalentAspectType.opposition =>
        l10n.transitDetailAspectReadingWesternOpposition,

      WesternEquivalentAspectType.quincunx =>
        l10n.transitDetailAspectReadingWesternQuincunx,

      WesternEquivalentAspectType.unknown =>
        l10n.transitDetailAspectReadingWesternUnknown,
    };

    return _joinParts([
      equivalent(casting, castingSign, receiving, receivingSign),
      l10n.transitDetailAspectSubjects(
        aspectingPlanet._focus(l10n),
        aspectedPlanet._focus(l10n),
      ),
    ]);
  }

  String detailGuidance(AppLocalizations l10n, AstrologyMode mode) {
    final casting = aspectingPlanet.displayName(l10n, mode: mode);

    final receiving = aspectedPlanet.displayName(l10n, mode: mode);

    if (aspectingPlanet == AstrologyPlanet.jupiter &&
        aspectedPlanet == AstrologyPlanet.moon &&
        aspectHouse == 9) {
      return l10n.transitDetailAspectGuidanceJupiterMoon;
    }

    return mode == AstrologyMode.vedic
        ? l10n.transitDetailAspectGuidanceVedic(casting, receiving)
        : l10n.transitDetailAspectGuidanceWestern(casting, receiving);
  }
}
