import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/models/responses/journal_calendar_day_response.dart';

import '../../../../support/journal_wire_golden.dart';

/// Parses the `calendarMonth` golden fixture — the real
/// `GET /journal/calendar` day-marker shape.
void main() {
  test('JournalCalendarDayResponse parses the calendarMonth golden list', () {
    final golden = journalGoldenList(
      'calendarMonth',
    ).cast<Map<String, dynamic>>();

    final days = golden.map(JournalCalendarDayResponse.fromJson).toList();

    expect(days, hasLength(golden.length));
    expect(days.single.day, golden.single['day']);
    expect(days.single.hasJournal, golden.single['hasJournal']);
    expect(days.single.toEntity().hasJournal, isTrue);
  });
}
