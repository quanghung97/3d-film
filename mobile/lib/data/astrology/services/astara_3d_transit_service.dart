import 'package:astara/core/services/device_timezone_service.dart';
import 'package:astara/data/calendar/apis/calendar_api.dart';
import 'package:astara/data/calendar/models/requests/personalized_calendar_request.dart';
import 'package:astara/data/calendar/models/responses/personalized_calendar_response.dart';
import 'package:astara/data/calendar/models/responses/personalized_calendar_transit_response.dart';
import 'package:astara/data/core/api_response_extensions.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/domain/core/failures/app_failure.dart';

/// Reads and interpolates the authenticated user's daily transit snapshots.
class Astara3dTransitService {
  Astara3dTransitService(this._api, this._deviceTimezone);

  final CalendarApi _api;
  final DeviceTimezoneService _deviceTimezone;

  /// Loads the two local-midnight snapshots around [at] and interpolates them.
  ///
  /// Dart can convert IANA zones only through the device's local timezone, so
  /// interpolation is unavailable when the effective account zone differs
  /// from the device zone. The result is marked approximate because Core Vedic
  /// supplies daily positions rather than arbitrary-instant positions.
  Future<PlanetTransitResult> load({
    required DateTime at,
    required String timezone,
    required AstrologyMode mode,
    required String languageCode,
  }) async {
    final evaluatedAtUtc = at.toUtc();
    final effectiveTimezone = timezone.trim();
    if (effectiveTimezone.isEmpty) {
      return _unavailable(
        PlanetTransitUnavailableReason.missingTimezone,
        evaluatedAtUtc,
      );
    }

    final deviceTimezone = await _deviceTimezone.getCurrentTimezone();
    if (deviceTimezone == null) {
      return _unavailable(
        PlanetTransitUnavailableReason.deviceTimezoneUnavailable,
        evaluatedAtUtc,
      );
    }
    if (!_sameTimezone(effectiveTimezone, deviceTimezone.trim())) {
      return _unavailable(
        PlanetTransitUnavailableReason.timezoneMismatch,
        evaluatedAtUtc,
      );
    }

    final localNow = at.toLocal();
    final localDate = DateTime.utc(localNow.year, localNow.month, localNow.day);
    final nextDate = localDate.add(const Duration(days: 1));

    List<PersonalizedCalendarDayResponse> days;
    try {
      days = await guardFailure(() async {
        final response = await _api.getPersonalizedCalendar(
          PersonalizedCalendarRequest(
            from: _formatDate(localDate),
            to: _formatDate(nextDate),
            mode: mode,
            language: languageCode,
            currentTimezone: effectiveTimezone,
          ),
        );
        return response.requireData().days;
      });
    } on AppFailure {
      return _unavailable(
        PlanetTransitUnavailableReason.requestFailed,
        evaluatedAtUtc,
      );
    }

    final snapshots = <_TransitSnapshot>[];
    for (final day in days) {
      final snapshotAtUtc = _localMidnightUtc(day.date);
      if (snapshotAtUtc != null) {
        snapshots.add(
          _TransitSnapshot(
            atUtc: snapshotAtUtc,
            positions: _positionsFrom(day.transits),
          ),
        );
      }
    }
    snapshots.sort((a, b) => a.atUtc.compareTo(b.atUtc));

    _TransitSnapshot? lower;
    _TransitSnapshot? upper;
    for (final snapshot in snapshots) {
      if (!snapshot.atUtc.isAfter(evaluatedAtUtc) &&
          (lower == null || snapshot.atUtc.isAfter(lower.atUtc))) {
        lower = snapshot;
      }
      if (snapshot.atUtc.isAfter(evaluatedAtUtc) &&
          (upper == null || snapshot.atUtc.isBefore(upper.atUtc))) {
        upper = snapshot;
      }
    }
    if (lower == null || upper == null) {
      return _unavailable(
        PlanetTransitUnavailableReason.snapshotsUnavailable,
        evaluatedAtUtc,
      );
    }

    final intervalMicros = upper.atUtc.difference(lower.atUtc).inMicroseconds;
    if (intervalMicros <= 0) {
      return _unavailable(
        PlanetTransitUnavailableReason.snapshotsUnavailable,
        evaluatedAtUtc,
      );
    }
    final interpolationFraction =
        (evaluatedAtUtc.difference(lower.atUtc).inMicroseconds / intervalMicros)
            .clamp(0.0, 1.0);

    final positions = <PlanetTransitPosition>[];
    for (final planet in AstrologyPlanet.values.take(9)) {
      final start = lower.positions[planet];
      final end = upper.positions[planet];
      if (start == null || end == null) continue;

      final delta = _shortestAngularDelta(
        start.longitudeDegrees,
        end.longitudeDegrees,
      );
      final longitude = _normalizeDegrees(
        start.longitudeDegrees + delta * interpolationFraction,
      );
      positions.add(
        PlanetTransitPosition(
          planet: planet,
          longitudeDegrees: longitude,
          retrograde: start.retrograde == end.retrograde
              ? start.retrograde
              : null,
        ),
      );
    }

    if (positions.isEmpty) {
      return _unavailable(
        PlanetTransitUnavailableReason.positionsUnavailable,
        evaluatedAtUtc,
      );
    }

    return PlanetTransitResult(
      status: PlanetTransitResultStatus.approximate,
      positions: List.unmodifiable(positions),
      evaluatedAtUtc: evaluatedAtUtc,
      lowerSnapshotAtUtc: lower.atUtc,
      upperSnapshotAtUtc: upper.atUtc,
      interpolationFraction: interpolationFraction,
    );
  }

  PlanetTransitResult _unavailable(
    PlanetTransitUnavailableReason reason,
    DateTime evaluatedAtUtc,
  ) => PlanetTransitResult(
    status: PlanetTransitResultStatus.unavailable,
    unavailableReason: reason,
    evaluatedAtUtc: evaluatedAtUtc,
  );

  bool _sameTimezone(String effectiveTimezone, String deviceTimezone) {
    if (effectiveTimezone == deviceTimezone) return true;
    const utcAliases = {'UTC', 'Etc/UTC', 'Etc/GMT', 'GMT'};
    return utcAliases.contains(effectiveTimezone) &&
        utcAliases.contains(deviceTimezone);
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  DateTime? _localMidnightUtc(String value) {
    final date = DateTime.tryParse(value);
    if (date == null || _formatDate(date) != value) return null;
    return DateTime(date.year, date.month, date.day).toUtc();
  }

  Map<AstrologyPlanet, _PlanetSnapshot> _positionsFrom(
    List<PersonalizedCalendarTransitResponse> transits,
  ) {
    final positions = <AstrologyPlanet, _PlanetSnapshot>{};
    for (final transit in transits) {
      final planet = _planetFromName(transit.planet);
      final signIndex = _signIndex(transit.sign);
      final degree = _parseDegree(transit.degree);
      if (planet == null || signIndex == null || degree == null) continue;
      positions.putIfAbsent(
        planet,
        () => _PlanetSnapshot(
          longitudeDegrees: signIndex * 30 + degree,
          retrograde: transit.retrograde,
        ),
      );
    }
    return positions;
  }

  AstrologyPlanet? _planetFromName(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'sun' => AstrologyPlanet.sun,
        'moon' => AstrologyPlanet.moon,
        'mercury' => AstrologyPlanet.mercury,
        'venus' => AstrologyPlanet.venus,
        'mars' => AstrologyPlanet.mars,
        'jupiter' => AstrologyPlanet.jupiter,
        'saturn' => AstrologyPlanet.saturn,
        'rahu' || 'north node' => AstrologyPlanet.rahu,
        'ketu' || 'south node' => AstrologyPlanet.ketu,
        _ => null,
      };

  int? _signIndex(String? value) => switch (value?.trim().toLowerCase()) {
    'aries' => 0,
    'taurus' => 1,
    'gemini' => 2,
    'cancer' => 3,
    'leo' => 4,
    'virgo' => 5,
    'libra' => 6,
    'scorpio' => 7,
    'sagittarius' => 8,
    'capricorn' => 9,
    'aquarius' => 10,
    'pisces' => 11,
    _ => null,
  };

  double? _parseDegree(String? value) {
    if (value == null) return null;
    final text = value.trim();
    final decimal = RegExp(r'^(\d{1,2}(?:[.,]\d+)?)$').firstMatch(text);
    if (decimal != null) {
      return _validDegrees(
        double.tryParse(decimal.group(1)!.replaceAll(',', '.')),
      );
    }

    final dms = RegExp(
      r'''^(\d{1,2}(?:[.,]\d+)?)\s*°(?:\s*(\d{1,2})\s*[′'](?:\s*(\d{1,2}(?:[.,]\d+)?)\s*[″"])?)?$''',
    ).firstMatch(text);
    if (dms == null) return null;
    final degrees = double.tryParse(dms.group(1)!.replaceAll(',', '.'));
    if (dms.group(2) != null &&
        (dms.group(1)!.contains('.') || dms.group(1)!.contains(','))) {
      return null;
    }
    final minutes = int.tryParse(dms.group(2) ?? '0');
    final seconds = double.tryParse((dms.group(3) ?? '0').replaceAll(',', '.'));
    if (minutes == null || minutes >= 60 || seconds == null || seconds >= 60) {
      return null;
    }
    return _validDegrees(
      degrees == null ? null : degrees + minutes / 60 + seconds / 3600,
    );
  }

  double? _validDegrees(double? value) =>
      value != null && value >= 0 && value < 30 ? value : null;

  double _shortestAngularDelta(double start, double end) =>
      (end - start + 540) % 360 - 180;

  double _normalizeDegrees(double value) => (value % 360 + 360) % 360;
}

final class _TransitSnapshot {
  const _TransitSnapshot({required this.atUtc, required this.positions});

  final DateTime atUtc;
  final Map<AstrologyPlanet, _PlanetSnapshot> positions;
}

final class _PlanetSnapshot {
  const _PlanetSnapshot({required this.longitudeDegrees, this.retrograde});

  final double longitudeDegrees;
  final bool? retrograde;
}
