import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_calendar/calendar_screen_test.dart'
    as calendar_journey;
import '../test/visual/calendar_safe_area_test.dart' as safe_area;

/// Exercises the real Calendar composition, month/day controllers, purpose
/// actions, simple selected-day phase notes, draft route and Journal gate with deterministic external fakes.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  calendar_journey.main();
  safe_area.main();
}
