import 'journal_wire_golden.dart';

/// The wire-golden capture (`backend/test/support/wire-golden.util.ts`)
/// normalizes non-deterministic values before writing the fixture: real ids
/// become the literal string `<normalized>` and real timestamps become the
/// literal string `<timestamp>`, since those vary on every e2e run.
///
/// Decoding such a fixture through a strict typed model (`DateTime` fields
/// in particular) throws on the literal placeholder text. This substitutes
/// a valid stand-in value for each placeholder MARKER — matched by value,
/// never by an assumed field name — so the fixture still exercises the real
/// wire keys/structure and still fails on a field rename (the model's
/// required key would simply be absent), while no longer choking on
/// non-deterministic content the golden never asserted in the first place.
Map<String, dynamic> resolveJournalGoldenPlaceholders(String key) {
  const validTimestamp = '2026-01-01T00:00:00.000Z';
  const validId = 'placeholder-id';
  return journalGolden(key).map((wireKey, value) {
    if (value == '<timestamp>') return MapEntry(wireKey, validTimestamp);
    if (value == '<normalized>') return MapEntry(wireKey, validId);
    return MapEntry(wireKey, value);
  });
}
