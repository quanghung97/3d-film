import 'package:integration_test/integration_test.dart';

import '../test/presentation/home/home_life_map_domain_content_test.dart'
    show lifeMapTabSwitchTests, lifeMapStreamingIndicatorJourneyTests;
import '../test/presentation/home/home_screen_test.dart'
    show lifeMapTableJourneyTests;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  lifeMapTabSwitchTests();
  lifeMapStreamingIndicatorJourneyTests();
  lifeMapTableJourneyTests();
}
