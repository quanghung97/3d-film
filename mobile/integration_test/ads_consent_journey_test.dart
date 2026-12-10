import 'dart:io';

import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import '../test/presentation/privacy/ads_consent_dialog_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerAdsConsentJourney(
    capture: (_) async {
      if (!Platform.isIOS) return;
      final stamp = DateTime.now()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll(RegExp('[-:]'), '')
          .replaceFirst('T', '-');
      final name = 'ad-measurement--choice--iphone-17e--vi--western--$stamp';
      final png = await binding.takeScreenshot(name);
      final documents = await getApplicationDocumentsDirectory();
      await File('${documents.path}/$name.png').writeAsBytes(png);
      // The CI runner may reinstall the app after this journey; record the file
      // location for collection before the next simulator build.
      // ignore: avoid_print
      print('Ads consent evidence: ${documents.path}/$name.png');
    },
  );
}
