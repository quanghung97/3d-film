import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/models/requests/create_journal_entry_request.dart';

import '../../../../support/journal_wire_golden.dart';

void main() {
  group('CreateJournalEntryRequest.toJson', () {
    test('matches the golden createEntryRequest body exactly when a title '
        'is set', () {
      final golden = journalGolden('createEntryRequest');
      final request = CreateJournalEntryRequest(
        body: golden['body'] as String,
        title: golden['title'] as String,
      );

      expect(request.toJson(), golden);
    });

    test('omits the title key entirely when absent', () {
      const request = CreateJournalEntryRequest(body: 'wire body untitled');

      expect(request.toJson(), {'body': 'wire body untitled'});
    });
  });
}
