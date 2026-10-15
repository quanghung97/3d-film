import 'dart:io';

import 'package:integration_test/integration_test.dart';

import '../test/support/journal_pin_single_gate_journey.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const captureDirectory = String.fromEnvironment('JOURNAL_EVIDENCE_DIR');
  registerJournalPinSingleGateJourney(
    useDeviceViewport: true,
    capture: captureDirectory.isEmpty
        ? null
        : (state) async {
            final timestamp = DateTime.now().toIso8601String().replaceAll(
              RegExp(r'[-:.]'),
              '',
            );
            final name =
                'journal--$state--iphone-14-pro-max--en--western--$timestamp';
            final bytes = await binding.takeScreenshot(name);
            final file = File('$captureDirectory/$name.png');
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes);
          },
  );
}
