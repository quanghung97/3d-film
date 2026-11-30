import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';

/// The demo's UTC daily sidereal snapshots and their interpolated positions.
final class Astara3dTransitSnapshots {
  Astara3dTransitSnapshots.fromJson(Map<String, dynamic> json)
    : _snapshots = (json['snapshots'] as List<dynamic>)
          .map((value) => _Snapshot.fromJson(value as Map<String, dynamic>))
          .toList(growable: false);

  final List<_Snapshot> _snapshots;

  /// First and last available snapshot instants, or null for an empty dataset.
  DateTime? get start => _snapshots.isEmpty ? null : _snapshots.first.at;
  DateTime? get end => _snapshots.isEmpty ? null : _snapshots.last.at;

  /// Uses the shortest angular arc and keeps the previous point if the next
  /// snapshot is missing that body, matching the source demo.
  PlanetTransitResult at(DateTime instant) {
    final atUtc = instant.toUtc();
    if (_snapshots.isEmpty ||
        atUtc.isBefore(_snapshots.first.at) ||
        atUtc.isAfter(_snapshots.last.at)) {
      return _unavailable(
        atUtc,
        PlanetTransitUnavailableReason.snapshotsUnavailable,
      );
    }

    var low = 0;
    var high = _snapshots.length - 1;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (_snapshots[middle].at.isBefore(atUtc)) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    final right = _snapshots[low];
    final exact = right.at == atUtc;
    final left = exact || low == 0 ? right : _snapshots[low - 1];
    final fraction = exact
        ? 0.0
        : atUtc.difference(left.at).inMicroseconds /
              right.at.difference(left.at).inMicroseconds;
    final positions = <PlanetTransitPosition>[];
    for (final entry in left.positions.entries) {
      final start = entry.value;
      final end = right.positions[entry.key] ?? start;
      final delta = (end.longitude - start.longitude + 540) % 360 - 180;
      positions.add(
        PlanetTransitPosition(
          planet: entry.key,
          longitudeDegrees: (start.longitude + delta * fraction + 360) % 360,
          retrograde: fraction < 0.5 ? start.retrograde : end.retrograde,
        ),
      );
    }
    if (positions.isEmpty) {
      return _unavailable(
        atUtc,
        PlanetTransitUnavailableReason.positionsUnavailable,
      );
    }
    return PlanetTransitResult(
      status: PlanetTransitResultStatus.approximate,
      positions: List.unmodifiable(positions),
      evaluatedAtUtc: atUtc,
      lowerSnapshotAtUtc: left.at,
      upperSnapshotAtUtc: right.at,
      interpolationFraction: fraction,
    );
  }

  static PlanetTransitResult _unavailable(
    DateTime instant,
    PlanetTransitUnavailableReason reason,
  ) => PlanetTransitResult(
    status: PlanetTransitResultStatus.unavailable,
    unavailableReason: reason,
    evaluatedAtUtc: instant,
  );
}

typedef _Position = ({double longitude, bool? retrograde});

final class _Snapshot {
  const _Snapshot({required this.at, required this.positions});

  factory _Snapshot.fromJson(Map<String, dynamic> json) {
    final raw = json['planets'] as Map<String, dynamic>;
    final positions = <AstrologyPlanet, _Position>{};
    for (final planet in AstrologyPlanet.values.take(9)) {
      final value = raw[planet.wireValue];
      if (value is! Map<String, dynamic>) continue;
      final longitude = value['longitude'];
      if (longitude is! num ||
          !longitude.isFinite ||
          longitude < 0 ||
          longitude >= 360) {
        continue;
      }
      positions[planet] = (
        longitude: longitude.toDouble(),
        retrograde: value['retrograde'] as bool?,
      );
    }
    return _Snapshot(
      at: DateTime.parse(json['at'] as String).toUtc(),
      positions: Map.unmodifiable(positions),
    );
  }

  final DateTime at;
  final Map<AstrologyPlanet, _Position> positions;
}
