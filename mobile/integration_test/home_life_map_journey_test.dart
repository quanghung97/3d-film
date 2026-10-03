import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content_test.dart'
    show lifeMapTabSwitchTests, lifeMapStreamingIndicatorJourneyTests;
import '../test/presentation/home/home_screen_test.dart'
    show chartTabJourneyTests;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  lifeMapTabSwitchTests();
  lifeMapStreamingIndicatorJourneyTests();
  chartTabJourneyTests();
}
