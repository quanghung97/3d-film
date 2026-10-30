import 'package:integration_test/integration_test.dart';

import '../test/presentation/splash/splash_screen_test.dart' as splash;
import '../test/presentation/onboarding/onboarding_language_test.dart'
    as journey;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  splash.splashScreenTests();
  journey.onboardingLanguageTests();
}
