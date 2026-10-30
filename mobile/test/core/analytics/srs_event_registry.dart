import 'dart:io';

/// One Sheet 1 row of `docs/srs/10-event-tracking.md`.
class SrsEventRow {
  const SrsEventRow({
    required this.number,
    required this.eventName,
    required this.kind,
  });

  /// The `#` column, e.g. `7` or `22b`. Unique across the sheet.
  final String number;

  /// The event name from the second column, without its backticks.
  final String eventName;

  /// The `Loại` column: `log_event` or `purchase`.
  final String kind;

  @override
  String toString() => 'SrsEventRow($number, $eventName, $kind)';
}

/// Parses Sheet 1 of the event-tracking SRS — the registry mobile instruments
/// against.
///
/// Read from the spec rather than copied into the test, so a row added or
/// renamed there fails this suite instead of silently diverging from
/// `AnalyticsEvent`. `flutter test` runs with `mobile/` as the working
/// directory, so the doc is reached by a fixed relative path, the same way
/// `journal_wire_golden.dart` reaches `../contracts`.
List<SrsEventRow> loadSrsSheet1Events() {
  final file = File('../docs/srs/10-event-tracking.md');
  if (!file.existsSync()) {
    throw StateError(
      'Missing ${file.path}. The docs/ submodule must be checked out for the '
      'analytics registry tests to compare against Sheet 1.',
    );
  }

  final lines = file.readAsLinesSync();
  final sheet1Start = lines.indexWhere((line) => line.startsWith('## Sheet 1'));
  if (sheet1Start == -1) {
    throw StateError('Sheet 1 heading not found in ${file.path}.');
  }

  final rowPattern = RegExp(
    r'^\|\s*(\S+)\s*\|\s*`([a-z0-9_]+)`\s*\|.*\|\s*([a-z_]+)\s*\|$',
  );
  final rows = <SrsEventRow>[];
  for (final line in lines.skip(sheet1Start + 1)) {
    if (line.startsWith('## ')) break;
    final match = rowPattern.firstMatch(line.trim());
    if (match == null) continue;
    rows.add(
      SrsEventRow(
        number: match.group(1)!,
        eventName: match.group(2)!,
        kind: match.group(3)!,
      ),
    );
  }

  if (rows.isEmpty) {
    throw StateError('No Sheet 1 event rows parsed from ${file.path}.');
  }
  return rows;
}

/// Parses the `Property` column of Sheet 3 — the user-property registry.
List<String> loadSrsSheet3Properties() {
  final file = File('../docs/srs/10-event-tracking.md');
  if (!file.existsSync()) {
    throw StateError(
      'Missing ${file.path}. The docs/ submodule must be checked out for the '
      'analytics registry tests to compare against Sheet 3.',
    );
  }

  final lines = file.readAsLinesSync();
  final start = lines.indexWhere((line) => line.startsWith('## Sheet 3'));
  if (start == -1) {
    throw StateError('Sheet 3 heading not found in ${file.path}.');
  }

  final rowPattern = RegExp(r'^\|\s*`([a-z0-9_]+)`\s*\|');
  final properties = <String>[];
  for (final line in lines.skip(start + 1)) {
    if (line.startsWith('## ')) break;
    final match = rowPattern.firstMatch(line.trim());
    if (match == null) continue;
    properties.add(match.group(1)!);
  }

  if (properties.isEmpty) {
    throw StateError('No Sheet 3 property rows parsed from ${file.path}.');
  }
  return properties;
}
