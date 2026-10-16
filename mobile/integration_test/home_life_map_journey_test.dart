import 'package:integration_test/integration_test.dart';
import '../test/app/router/app_router_test.dart'
    show lifeMapPriestQuestionRoutingTests;
import '../test/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen_test.dart'
    as planet_detail;
import '../test/presentation/nav_chart/life_map_house_detail_screen_test.dart'
    as house_detail;

import '../test/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content_test.dart'
    as life_map;
import '../test/presentation/nav_chart/chart_life_map_navigation_test.dart'
    as chart_navigation;
import '../test/presentation/home/home_screen_test.dart'
    show chartTabJourneyTests;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final timestamp = DateTime.now()
      .toIso8601String()
      .replaceAll(RegExp('[^0-9]'), '')
      .substring(0, 14);
  life_map.lifeMapTabSwitchTests();
  life_map.lifeMapStreamingIndicatorJourneyTests();
  life_map.lifeMapAnnualCacheJourneyTests();
  life_map.lifeAspectFreePreviewJourneyTests(
    capture: (tester, state) async {
      await binding.takeScreenshot(
        'life-aspect--$state--iphone-14-pro-max--en--western--$timestamp',
      );
    },
  );
  chartTabJourneyTests();
  chart_navigation.main();
  house_detail.main();
  planet_detail.main();
  lifeMapPriestQuestionRoutingTests();
}
