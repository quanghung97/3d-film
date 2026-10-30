import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content_test.dart'
    as journey;
import '../test/presentation/home/home_screen_test.dart'
    show lifeMapTopicSettingsJourneyTests;

/// Exercises the SSE stack and Home's Life Map topic retention across setting
/// changes on a device, with controlled HTTP and repository boundaries.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  lifeMapTopicSettingsJourneyTests();
  journey.main();
}
