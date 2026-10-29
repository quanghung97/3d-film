import 'package:integration_test/integration_test.dart';

import '../test/presentation/onboarding/onboarding_language_test.dart'
    as journey;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  journey.onboardingLanguageTests();
}
