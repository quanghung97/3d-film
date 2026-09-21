import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/models/responses/journal_entry_response.dart';

import '../../../../support/journal_wire_golden.dart';
import '../../../../support/journal_wire_golden_fixtures.dart';

/// Parses `contracts/journal/wire-golden.json`'s `entryWithTitle`/
/// `entryWithoutTitle` fixtures — the real shapes captured from the
/// backend's `JournalEntryDto` — instead of hand-typed JSON, so a backend
/// field rename fails this test rather than a parser that silently reads
/// `null` at runtime. `id`/`calendarDayId`/timestamp values are normalized
/// placeholders in the capture (non-deterministic per e2e run); see
/// `resolveJournalGoldenPlaceholders` for why those specific values are
/// substituted before decoding.
void main() {
  group('JournalEntryResponse.fromJson / toEntity', () {
    test('the golden still carries every key this model reads', () {
      // Asserted on the KEYS, not on decoded values. A nullable field like
      // `title` decodes to null both when the backend sends null and when the
      // backend renamed the key, so `expect(entity.title, rawJson['title'])`
      // passes in both cases — it compares null to null and proves nothing.
      // Only a key-presence check fails on a rename.
      for (final key in const <String>['entryWithTitle', 'entryWithoutTitle']) {
        expect(
          journalGolden(key).keys,
          containsAll(<String>[
            'id',
            'calendarDayId',
            'body',
            'title',
            'entryTimestamp',
            'createdAt',
            'updatedAt',
          ]),
          reason: '$key lost a key JournalEntryResponse reads',
        );
      }
    });

    test('maps every entryWithTitle field onto the entity', () {
      final rawJson = journalGolden('entryWithTitle');
      final json = resolveJournalGoldenPlaceholders('entryWithTitle');

      final entity = JournalEntryResponse.fromJson(json).toEntity();

      expect(entity.body, rawJson['body']);
      expect(entity.title, isNotNull);
      expect(entity.title, rawJson['title']);
      expect(entity.id, json['id']);
      expect(entity.calendarDayId, json['calendarDayId']);
    });

    test('preserves a null title from entryWithoutTitle rather than '
        'coercing it to an empty string', () {
      final rawJson = journalGolden('entryWithoutTitle');
      // The key must be present AND null: a dropped key would also read as
      // null here, and that is drift, not "no title".
      expect(rawJson.containsKey('title'), isTrue);
      expect(rawJson['title'], isNull);
      final json = resolveJournalGoldenPlaceholders('entryWithoutTitle');

      final entity = JournalEntryResponse.fromJson(json).toEntity();

      expect(entity.title, isNull);
      expect(entity.body, rawJson['body']);
    });
  });
}
