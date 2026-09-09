import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/constants/app_constants.dart';

void main() {
  test('defines the total number of onboarding steps', () {
    expect(AppConstants.onboardingTotalSteps, 8);
  });
}
