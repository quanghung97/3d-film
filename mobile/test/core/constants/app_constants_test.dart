import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/constants/app_constants.dart';

void main() {
  test('defines the total number of onboarding steps', () {
    expect(AppConstants.onboardingTotalSteps, 8);
  });

  test('accounts for the welcome screen before profile progress', () {
    expect(AppConstants.onboardingProfileStep, 2);
    expect(AppConstants.onboardingBirthDateStep, 3);
    expect(AppConstants.onboardingAddressStep, 4);
    expect(AppConstants.onboardingBirthTimeStep, 5);
    expect(AppConstants.onboardingBirthTimePickerStep, 5);
    expect(AppConstants.onboardingInterestsStep, 6);
  });

  test('maps reading pages to their explicit semantic progress', () {
    expect(AppConstants.onboardingReadingVoicePhysicalPage, 7);
    expect(AppConstants.onboardingReadingLengthPhysicalPage, 8);
    expect(AppConstants.onboardingReadingVoiceStep, 6);
    expect(AppConstants.onboardingReadingLengthStep, 7);
    expect(
      AppConstants.onboardingSemanticStepForPhysicalPage(
        AppConstants.onboardingReadingVoicePhysicalPage,
      ),
      AppConstants.onboardingReadingVoiceStep,
    );
    expect(
      AppConstants.onboardingSemanticStepForPhysicalPage(
        AppConstants.onboardingReadingLengthPhysicalPage,
      ),
      AppConstants.onboardingReadingLengthStep,
    );
  });
}
