import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';

/// Parses Western `period.planetaryPeriods` into typed periods.
///
/// Reads `majorPeriods[].{planet,startDate,endDate,subPeriods[]}`. The stale
/// `currentPeriod` strings are ignored; unknown bodies and unparseable dates
/// are skipped rather than guessed.
List<ChartLifePeriod> westernLifePeriodsFromJson(Map<String, Object?>? json) {
  final majors = json?['majorPeriods'];
  if (majors is! List) return const [];
  return _parseList(majors, withChildren: true, childrenKey: 'subPeriods');
}

/// Parses Vedic `dasha.vimshottariDasha.mahadashas` into typed periods.
///
/// Reads `{planet,startDate,endDate,antardasas[]}` and the legacy
/// `{lord,start,end}`.
List<ChartLifePeriod> vedicLifePeriodsFromJson(
  List<Map<String, Object?>>? json,
) => json == null
    ? const []
    : _parseList(json, withChildren: true, childrenKey: 'antardasas');

List<ChartLifePeriod> _parseList(
  List<Object?> records, {
  required bool withChildren,
  String childrenKey = '',
}) {
  final periods = <ChartLifePeriod>[];
  for (final record in records) {
    if (record is! Map) continue;
    final period = _parse(
      record,
      withChildren: withChildren,
      childrenKey: childrenKey,
    );
    if (period != null) periods.add(period);
  }
  return List.unmodifiable(periods);
}

ChartLifePeriod? _parse(
  Map<Object?, Object?> record, {
  required bool withChildren,
  required String childrenKey,
}) {
  final planet = _planet(record['planet'] ?? record['lord']);
  final start = _date(record['startDate'] ?? record['start']);
  final end = _date(record['endDate'] ?? record['end']);
  if (planet == null || start == null || end == null) return null;
  if (!end.isAfter(start)) return null;
  final subs = record[childrenKey];
  return ChartLifePeriod(
    planet: planet,
    start: start,
    end: end,
    meaning: switch (record['meaning']) {
      final Map meaning => Map<String, String>.unmodifiable({
        for (final entry in meaning.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
      }),
      _ => null,
    },
    children: withChildren && subs is List
        ? _parseList(subs, withChildren: false)
        : const [],
  );
}

AstrologyPlanet? _planet(Object? raw) {
  if (raw is! String) return null;
  final name = raw.trim().toLowerCase();
  if (name == 'north node') return AstrologyPlanet.rahu;
  if (name == 'south node') return AstrologyPlanet.ketu;
  for (final planet in AstrologyPlanet.values) {
    if (planet != AstrologyPlanet.unknown &&
        planet.wireValue.toLowerCase() == name) {
      return planet;
    }
  }
  return null;
}

final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})(?:[T ].*)?$');

/// Reads the calendar day written at the start of an ISO date or timestamp.
///
/// The written day is kept as-is (no offset conversion), and a day that does
/// not exist (e.g. `2026-02-31`) is rejected rather than rolled forward.
DateTime? _date(Object? raw) {
  if (raw is! String) return null;
  final match = _isoDate.firstMatch(raw.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}
