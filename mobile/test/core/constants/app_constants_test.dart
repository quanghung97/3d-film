import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/constants/app_constants.dart';

void main() {
  test('defines the total number of onboarding steps', () {
    expect(AppConstants.onboardingTotalSteps, 8);
  });

  test('keeps the implemented onboarding steps one-based', () {
    expect(AppConstants.onboardingProfileStep, 1);
    expect(AppConstants.onboardingBirthDateStep, 2);
    expect(AppConstants.onboardingAddressStep, 3);
    expect(AppConstants.onboardingBirthTimeStep, 4);
    expect(AppConstants.onboardingBirthTimePickerStep, 5);
    expect(AppConstants.onboardingInterestsStep, 6);
  });
}
