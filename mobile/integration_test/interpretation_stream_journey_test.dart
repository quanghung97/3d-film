import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_chart/widgets/life_aspects/chart_life_aspect_content_test.dart'
    as journey;

/// Exercises HTTP SSE bytes through the real parser, repository, BLoC and
/// Home renderer on a device. Only the HTTP adapter is controlled.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  journey.main();
}
