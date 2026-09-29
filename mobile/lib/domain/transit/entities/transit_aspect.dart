import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';

part 'transit_aspect.freezed.dart';

/// One transit-transit Parashara Drishti aspect cycle, as Home reads it.
///
/// Mirrors the backend's `TransitAspectDto`
/// (`backend/src/modules/home/dto/transit-aspect.dto.ts`), reduced to what
/// Home shows. Drishti is **directional**: [aspectingPlanet] casts the
/// aspect onto [aspectedPlanet], which is why the Vedic subtitle names each
/// planet's own sign rather than describing an axis.
@freezed
abstract class TransitAspect with _$TransitAspect {
  const TransitAspect._();

  const factory TransitAspect({
    /// The partner's identity for this pair and aspect. Stable per cycle, but
    /// the same pair recurs across windows — address rows by [identityKey].
    required String pairKey,

    /// The planet casting the aspect.
    required AstrologyPlanet aspectingPlanet,

    /// The planet receiving it.
    required AstrologyPlanet aspectedPlanet,

    /// The sign [aspectingPlanet] occupies.
    required ZodiacSign aspectingSign,

    /// The sign [aspectedPlanet] occupies.
    required ZodiacSign aspectedSign,

    /// The whole-sign Drishti house, 1–12. The structured form of the
    /// partner's `aspectType` prose, and what the Vedic headline renders.
    required int aspectHouse,

    /// The Western wording for the same fact, derived by the backend from
    /// [aspectHouse]. Not a longitude-based calculation — see the enum.
    required WesternEquivalentAspectType westernEquivalentAspectType,

    /// Whether [aspectingPlanet] is retrograde, shown as `℞`.
    required bool aspectingRetrograde,

    /// Whether [aspectedPlanet] is retrograde, shown as `℞`.
    required bool aspectedRetrograde,

    /// When the aspect comes into range, in device-local time.
    required DateTime entryAt,

    /// The exact Drishti moment, in device-local time. Western mode labels
    /// this "Peak" rather than "Exact", because it is not the exact moment of
    /// a degree-based Western aspect.
    required DateTime exactAt,

    /// When the aspect passes out of range, in device-local time.
    required DateTime exitAt,

    /// Optional Markdown description supplied by the transit feed.
    String? description,
  }) = _TransitAspect;

  /// Stable per-row identity for widget keys.
  ///
  /// [pairKey] alone is not enough: the same planets can form the same aspect
  /// again in a later window within the feed's fortnight, which would collide
  /// two visible rows onto one key.
  String get identityKey => '$pairKey:${exactAt.toUtc().toIso8601String()}';
}
