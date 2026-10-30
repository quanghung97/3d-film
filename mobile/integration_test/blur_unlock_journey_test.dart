import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content_test.dart'
    as chart;
import '../test/presentation/synastry/synastry_reading_screen_test.dart'
    as synastry;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final timestamp = DateTime.now()
      .toIso8601String()
      .replaceAll(RegExp('[^0-9]'), '')
      .substring(0, 14);
  chart.blurUnlockJourneyTests(
    capture: (tester, state) async {
      await binding.takeScreenshot(
        'unlock-blur--$state--iphone-14-pro-max--en--western--$timestamp',
      );
    },
  );
  synastry.synastryMarkdownContrastJourneyTests(
    capture: (tester, state) async {
      await binding.takeScreenshot(
        'markdown-contrast--synastry-$state--iphone-14-pro-max--en--western--$timestamp',
      );
    },
  );
  synastry.synastryBlurUnlockJourneyTests(
    capture: (tester, state) async {
      await binding.takeScreenshot(
        'unlock-blur--$state--iphone-14-pro-max--en--western--$timestamp',
      );
    },
  );
}
