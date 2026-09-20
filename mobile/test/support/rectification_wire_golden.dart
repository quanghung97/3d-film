import 'dart:convert';
import 'dart:io';

/// Loads `contracts/rectification/wire-golden.json` — the single source of
/// truth for the rectification wire contract, generated ONLY by
/// `backend/test/modules/rectification/rectification.e2e-spec.ts` driving a
/// mocked gRPC stream through the real controller/service
/// (`wire-golden.util.ts`'s `assertWireGolden`).
///
/// Mobile tests read frames/request bodies from here instead of hand-typing
/// wire JSON, so a backend rename or re-nesting fails these tests instead of
/// silently shipping past a hand-authored fixture that encodes the same
/// wrong assumption on both sides.
///
/// `flutter test` runs with the package root (`mobile/`) as the working
/// directory, so the fixture is reached via a fixed relative path — no env
/// var or generation step needed.
Map<String, dynamic> loadRectificationWireGolden() {
  final file = File('../contracts/rectification/wire-golden.json');
  final decoded = jsonDecode(file.readAsStringSync());
  return decoded as Map<String, dynamic>;
}

/// Encodes a golden frame object as one SSE `data: {...}\n\n` line, exactly
/// as `RectificationController.writeEvent` serializes it.
String sseFrame(Map<String, dynamic> frame) =>
    'data: ${jsonEncode(frame)}\n\n';
