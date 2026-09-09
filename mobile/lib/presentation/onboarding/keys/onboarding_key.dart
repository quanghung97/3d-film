import 'package:flutter/foundation.dart';

/// Stable widget keys for the onboarding profile step.
abstract final class OnboardingKey {
  static const screen = ValueKey<String>('onboarding.screen');
  static const title = ValueKey<String>('onboarding.title');
  static const stepLabel = ValueKey<String>('onboarding.stepLabel');
  static const profileCard = ValueKey<String>('onboarding.profileCard');
  static const nameField = ValueKey<String>('onboarding.nameField');
  static const continueButton = ValueKey<String>('onboarding.continueButton');

  static ValueKey<String> genderOption(String value) =>
      ValueKey<String>('onboarding.genderOption.$value');

  static ValueKey<String> orientationOption(String value) =>
      ValueKey<String>('onboarding.orientationOption.$value');
}
