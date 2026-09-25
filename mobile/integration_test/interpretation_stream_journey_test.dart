import 'package:integration_test/integration_test.dart';

import '../test/presentation/home/home_life_map_domain_content_test.dart'
    as journey;

/// Exercises HTTP SSE bytes through the real parser, repository, BLoC and
/// Home renderer on a device. Only the HTTP adapter is controlled.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  journey.main();
}
