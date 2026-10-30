import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final feature =
      Platform.environment['UI_EVIDENCE_FEATURE'] ??
      'mobile-orientation-removal';
  await integrationDriver(
    onScreenshot:
        (String name, List<int> bytes, [Map<String, Object?>? args]) async {
          final image = File(
            '../.ui-workspace/$feature/app_screenshots/$name.png',
          );
          await image.parent.create(recursive: true);
          await image.writeAsBytes(bytes);
          return true;
        },
    responseDataCallback: (_) async {},
    writeResponseOnFailure: true,
  );
}
