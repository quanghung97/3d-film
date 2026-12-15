import 'dart:io';

import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import '../test/app/router/app_router_test.dart' as router_journey;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  router_journey.registerProfileAccountSettingsJourney(
    capture: (state) async {
      if (!Platform.isIOS) return;
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll(RegExp('[-:]'), '')
          .replaceFirst('T', '-');
      const revision = String.fromEnvironment(
        'UI_EVIDENCE_REVISION',
        defaultValue: 'after',
      );
      final separator = state.indexOf('-');
      final screen = state.substring(0, separator);
      final detail = state.substring(separator + 1);
      final name =
          '$screen--$revision-$detail--iphone-17e--en--western--$stamp';
      final bytes = await binding.takeScreenshot(name);
      final directory = await getApplicationDocumentsDirectory();
      await File('${directory.path}/$name.png').writeAsBytes(bytes);
    },
  );
}
