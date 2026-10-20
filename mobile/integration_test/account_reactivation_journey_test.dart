import 'package:integration_test/integration_test.dart';

import '../test/presentation/login/login_screen_test.dart' as login_journey;

/// Verifies the real login controller and ornamental recovery dialog against
/// controlled provider/backend boundaries, including both explicit choices.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  login_journey.main();
}
