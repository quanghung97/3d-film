import 'package:astara/domain/astrology/entities/astrology_planet.dart';

/// Accuracy state for positions derived from consecutive daily transit samples.
enum PlanetTransitResultStatus {
  /// No safely interpolated positions are available.
  unavailable,

  /// Positions were interpolated between adjacent local-midnight snapshots.
  approximate,
}

/// Why the service could not produce a transit position set.
enum PlanetTransitUnavailableReason {
  /// No effective IANA timezone was supplied for the request.
  missingTimezone,

  /// The device timezone could not be read for local-midnight conversion.
  deviceTimezoneUnavailable,

  /// The effective timezone did not match the device timezone used for conversion.
  timezoneMismatch,

  /// The Personalized Calendar request failed or returned no payload.
  requestFailed,

  /// The screen has no loader or authenticated user to request positions for.
  dependencyUnavailable,

  /// The response did not contain two snapshots around the requested instant.
  snapshotsUnavailable,

  /// No planet had a valid position in both surrounding snapshots.
  positionsUnavailable,
}

/// Transit positions for one requested instant, interpolated from daily facts.
final class PlanetTransitResult {
  const PlanetTransitResult({
    required this.status,
    this.positions = const [],
    this.unavailableReason,
    this.evaluatedAtUtc,
    this.lowerSnapshotAtUtc,
    this.upperSnapshotAtUtc,
    this.interpolationFraction,
  });

  /// Whether this result is unavailable or an explicitly approximate sample.
  final PlanetTransitResultStatus status;

  /// Only planets with valid positions in both source snapshots.
  final List<PlanetTransitPosition> positions;

  /// The reason for `unavailable`; null for an approximate result.
  final PlanetTransitUnavailableReason? unavailableReason;

  /// Requested instant normalized to UTC, when supplied by the caller.
  final DateTime? evaluatedAtUtc;

  /// Earlier source snapshot instant normalized to UTC, when available.
  final DateTime? lowerSnapshotAtUtc;

  /// Later source snapshot instant normalized to UTC, when available.
  final DateTime? upperSnapshotAtUtc;

  /// Fraction from the earlier to later snapshot, from zero through one.
  final double? interpolationFraction;
}

/// One planet's interpolated ecliptic longitude and stable daily motion fact.
final class PlanetTransitPosition {
  const PlanetTransitPosition({
    required this.planet,
    required this.longitudeDegrees,
    this.retrograde,
  });

  /// Canonical planet identity, including Rahu/Ketu for Western node aliases.
  final AstrologyPlanet planet;

  /// Normalized ecliptic longitude in degrees in the half-open range [0, 360).
  final double longitudeDegrees;

  /// Retrograde only when both daily snapshots agree; otherwise unavailable.
  final bool? retrograde;
}
