import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content_test.dart'
    as life_map;
import '../test/presentation/nav_chart/chart_life_map_navigation_test.dart'
    as chart_navigation;
import '../test/presentation/home/home_screen_test.dart'
    show chartTabJourneyTests;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  life_map.lifeMapTabSwitchTests();
  life_map.lifeMapStreamingIndicatorJourneyTests();
  life_map.lifeMapAnnualCacheJourneyTests();
  chartTabJourneyTests();
  chart_navigation.main();
}
