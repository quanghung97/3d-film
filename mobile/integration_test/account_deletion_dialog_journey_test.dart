import 'package:integration_test/integration_test.dart';

import '../test/presentation/nav_profile/profile_screen_test.dart'
    as profile_journey;

/// Opens and cancels the real Profile deletion dialog with controlled services.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  profile_journey.main();
}
