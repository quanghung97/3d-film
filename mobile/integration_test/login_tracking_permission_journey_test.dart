import 'package:integration_test/integration_test.dart';

import '../test/presentation/login/login_screen_test.dart' as login_journey;

/// Runs the login journey with the native ATT boundary controlled by a channel
/// fake. Native dialog language and presentation still require an iOS device.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  login_journey.main();
}
