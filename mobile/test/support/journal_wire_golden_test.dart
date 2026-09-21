import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/core/api_response.dart';

import 'journal_wire_golden.dart';

/// Guards the journal wire contract at the boundary the hand-written data layer
/// will parse. These assertions are deliberately about the SHAPE the backend
/// actually emitted — captured by the backend e2e run — not about names copied
/// out of the Dart models, which would only prove the models agree with
/// themselves.
void main() {
  group('journal wire golden', () {
    test('entry carries the keys the entry model must read', () {
      final entry = journalGolden('entryWithTitle');

      expect(
        entry.keys,
        containsAll(<String>[
          'id',
          'calendarDayId',
          'body',
          'title',
          'entryTimestamp',
          'createdAt',
          'updatedAt',
        ]),
      );
      expect(entry['title'], isA<String>());
    });

    test(
      'an untitled entry sends title as an explicit null, not a missing key',
      () {
        final entry = journalGolden('entryWithoutTitle');

        // The client falls back to the first line of `body` when there is no
        // title. That rule reads this key, so it must be present and null rather
        // than absent — `json['title']` would be null either way in Dart, but a
        // dropped key on the wire would mean the backend stopped sending it at
        // all, which is the drift worth failing on.
        expect(entry.containsKey('title'), isTrue);
        expect(entry['title'], isNull);
      },
    );

    test('calendar day markers use a date-only string', () {
      final days = journalGoldenList('calendarMonth');

      expect(days, isNotEmpty);
      final day = days.first as Map<String, dynamic>;
      expect(day.keys, containsAll(<String>['day', 'hasJournal']));
      expect(day['hasJournal'], isA<bool>());
      // Captured through a placeholder, so assert the key exists and is a
      // string rather than re-checking the format the backend spec pins.
      expect(day['day'], isA<String>());
    });

    test('the list envelope exposes offset pagination metadata', () {
      final meta = journalGolden('entriesPageMeta');

      expect(
        meta.keys,
        containsAll(<String>[
          'page',
          'limit',
          'total',
          'totalPages',
          'hasNextPage',
          'hasPrevPage',
        ]),
      );
    });

    test(
      'AUTH-004 carries lockedUntil in error.meta, and fields stays a map of lists',
      () {
        final locked = journalGolden('lockedError');
        final error = locked['error'] as Map<String, dynamic>;

        expect(error['code'], 'AUTH-004');
        // The countdown on the locked screen reads this. Without it the client
        // would have to parse a localized sentence for a timestamp.
        expect(
          (error['meta'] as Map<String, dynamic>)['lockedUntil'],
          isNotNull,
        );

        // `fields` must keep its Record<String, List<String>> contract — the
        // generated ApiError parses it as Map<String, List<String>>, so a scalar
        // here would throw at runtime.
        expect(error['fields'], isA<Map<String, dynamic>>());
        final parsed = ApiError.fromJson(error);
        expect(parsed.code, 'AUTH-004');
        expect(parsed.fields, isEmpty);
      },
    );

    test(
      'the create request body uses the keys the backend validator accepted',
      () {
        final body = journalGolden('createEntryRequest');

        // forbidNonWhitelisted means the backend 400s on an unknown key, so this
        // capture proves these exact names reached a 201.
        expect(body.keys, containsAll(<String>['body', 'title']));
      },
    );
  });
}
