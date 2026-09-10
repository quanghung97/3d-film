import 'package:flutter/material.dart';

/// Application-wide values shared by more than one feature.
abstract final class AppConstants {
  /// Number of steps in the astrology onboarding flow.
  static const int onboardingTotalSteps = 8;

  /// One-based number of the profile step in the onboarding flow.
  static const int onboardingProfileStep = 1;

  /// One-based number of the birthdate step in the onboarding flow.
  static const int onboardingBirthDateStep = 2;

  /// One-based number of the birthplace step in the onboarding flow.
  static const int onboardingAddressStep = 3;

  /// One-based number of the exact birth-time step in the onboarding flow.
  static const int onboardingBirthTimeStep = 4;

  /// One-based number of the exact birth-time picker step in the onboarding flow.
  static const int onboardingBirthTimePickerStep = 5;

  /// One-based number of the interests step in the onboarding flow.
  static const int onboardingInterestsStep = 6;

  /// Design fixture used as the initial date shown by the birthdate picker.
  static final DateTime onboardingDefaultBirthDate = DateTime(1996, 7, 16);

  /// Design fixture used as the initial time shown by the birth-time picker.
  static const TimeOfDay onboardingDefaultBirthTime = TimeOfDay(
    hour: 16,
    minute: 0,
  );
}
