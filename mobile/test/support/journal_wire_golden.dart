import 'dart:convert';
import 'dart:io';

/// Loads `contracts/journal/wire-golden.json` — the single source of truth for
/// the journal wire contract, generated ONLY by
/// `backend/test/modules/journal/journal.e2e-spec.ts` driving the real
/// controller/service against a real database (`test/support/wire-golden.util.ts`).
///
/// This repository generates no client from OpenAPI: `journal_api.dart` and its
/// models are written by hand. These fixtures are therefore the only mechanism
/// that turns a backend rename into a failing mobile test rather than a parser
/// that silently reads `null` at runtime.
///
/// `flutter test` runs with the package root (`mobile/`) as the working
/// directory, so the fixture is reached via a fixed relative path — no env var
/// or generation step needed.
Map<String, dynamic> loadJournalWireGolden() {
  final file = File('../contracts/journal/wire-golden.json');
  final decoded = jsonDecode(file.readAsStringSync());
  return decoded as Map<String, dynamic>;
}

/// One captured fixture by key, e.g. `entryWithTitle`, `lockedError`.
///
/// Throws rather than returning null when a key is absent: a missing fixture
/// means the backend capture was removed or renamed, which is exactly the drift
/// these tests exist to catch.
Map<String, dynamic> journalGolden(String key) {
  final golden = loadJournalWireGolden();
  final value = golden[key];
  if (value == null) {
    throw StateError(
      'Missing journal wire-golden fixture "$key". Regenerate with '
      'UPDATE_GOLDEN=1 npm run test:e2e -- journal from backend/ after '
      'reviewing the contract change.',
    );
  }
  return value as Map<String, dynamic>;
}

/// A captured fixture whose top level is a list, e.g. `calendarMonth`.
List<dynamic> journalGoldenList(String key) {
  final golden = loadJournalWireGolden();
  final value = golden[key];
  if (value == null) {
    throw StateError('Missing journal wire-golden fixture "$key".');
  }
  return value as List<dynamic>;
}
