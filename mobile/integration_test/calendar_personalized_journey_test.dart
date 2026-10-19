import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_calendar/calendar_screen_test.dart'
    as calendar_journey;

/// Exercises the real Calendar composition, month/day controllers, purpose
/// actions, draft route and Journal gate with deterministic external fakes.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  calendar_journey.main();
}
