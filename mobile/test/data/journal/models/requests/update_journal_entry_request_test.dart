import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/models/requests/update_journal_entry_request.dart';

void main() {
  group('UpdateJournalEntryRequest.toJson', () {
    test('always includes a null title so the server clears the stored '
        'value instead of keeping it', () {
      const request = UpdateJournalEntryRequest(
        body: 'updated body',
        title: null,
      );

      expect(request.toJson(), {'body': 'updated body', 'title': null});
    });

    test('includes a non-null title verbatim', () {
      const request = UpdateJournalEntryRequest(
        body: 'updated body',
        title: 'New title',
      );

      expect(request.toJson(), {
        'body': 'updated body',
        'title': 'New title',
      });
    });
  });
}
