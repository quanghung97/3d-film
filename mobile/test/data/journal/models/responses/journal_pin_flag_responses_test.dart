import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/models/responses/journal_ai_optin_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_delete_entry_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_reset_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_pin_set_response.dart';
import 'package:lifelight/data/journal/models/responses/journal_unlock_response.dart';

/// These trivial single-boolean-flag response shapes are not captured in
/// `contracts/journal/wire-golden.json` (the e2e capture only asserted the
/// substantive shapes), so this parses hand-typed JSON matching the
/// controller's declared return types instead.
void main() {
  test('JournalPinSetResponse.fromJson parses the set flag', () {
    expect(JournalPinSetResponse.fromJson({'set': true}).set, isTrue);
  });

  test('JournalUnlockResponse.fromJson parses the unlocked flag', () {
    expect(JournalUnlockResponse.fromJson({'unlocked': true}).unlocked, isTrue);
  });

  test('JournalPinResetResponse.fromJson parses the reset flag', () {
    expect(JournalPinResetResponse.fromJson({'reset': true}).reset, isTrue);
  });

  test('JournalDeleteEntryResponse.fromJson parses the deleted flag', () {
    expect(
      JournalDeleteEntryResponse.fromJson({'deleted': true}).deleted,
      isTrue,
    );
  });

  test('JournalAiOptinResponse.fromJson parses the toggled value', () {
    expect(
      JournalAiOptinResponse.fromJson({'journalAiOptin': false}).journalAiOptin,
      isFalse,
    );
  });
}
