import 'package:integration_test/integration_test.dart';

import '../test/presentation/onboarding/onboarding_screen_test.dart'
    as onboarding;

// Reuse the real carousel → permission → Profile fixtures and external location
// fake on-device; native OS dialogs themselves are not exercised here.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  onboarding.onboardingScreenTests(locationJourneyOnly: true);
}
