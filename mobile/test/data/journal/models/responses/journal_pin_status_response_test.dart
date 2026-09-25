import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_status_response.dart';

void main() {
  test('parses the PIN status and its optional lockout deadline', () {
    final status = JournalPinStatusResponse.fromJson({
      'set': true,
      'unlocked': false,
      'lockedUntil': '2026-09-22T14:00:00.000Z',
    });

    expect(status.set, isTrue);
    expect(status.unlocked, isFalse);
    expect(status.lockedUntil, DateTime.utc(2026, 9, 22, 14));
    expect(status.toEntity().lockedUntil, status.lockedUntil);
  });

  test(
    'preserves the server-issued lease and its expiry for an unlocked status',
    () {
      final status = JournalPinStatusResponse.fromJson({
        'set': true,
        'unlocked': true,
        'leaseId': 'family-lease-1',
        'unlockedUntil': '2026-09-22T14:15:00.000Z',
        'lockedUntil': null,
      });

      expect(status.toJson()['leaseId'], 'family-lease-1');
      expect(status.toJson()['unlockedUntil'], '2026-09-22T14:15:00.000Z');
      expect(
        status.toEntity().unlockedUntil,
        DateTime.utc(2026, 9, 22, 14, 15),
      );
    },
  );

  test('keeps an unlocked status free of a lockout deadline', () {
    final status = JournalPinStatusResponse.fromJson({
      'set': true,
      'unlocked': true,
      'lockedUntil': null,
    });

    expect(status.toEntity().set, isTrue);
    expect(status.toEntity().unlocked, isTrue);
    expect(status.lockedUntil, isNull);
  });
}
