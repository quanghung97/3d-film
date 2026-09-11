import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/onboarding/models/requests/complete_onboarding_request.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submission.dart';

void main() {
  test('serializes onboarding enums using their annotated backend values', () {
    final request = CompleteOnboardingRequest.fromEntity(
      const OnboardingSubmission(
        name: 'Linh',
        gender: Gender.female,
        sexualOrientation: SexualOrientation.homosexuality,
        preferredInterpretationStyle: OnboardingReadingVoice.digitalSoulmate,
        preferredInterpretationLength: OnboardingReadingLengthEnum.brief,
        selectedInterest: OnboardingInterest.spirituality,
        birthTimeKnown: true,
        birthDate: '1996-07-17',
        birthTime: '16:00:00',
        birthCity: 'Ho Chi Minh City',
        timezone: 'Asia/Ho_Chi_Minh',
        birthLatitude: 10.8231,
        birthLongitude: 106.6297,
        tosAccepted: true,
        financeDisclaimerShown: true,
      ),
    );

    expect(request.toJson(), {
      'name': 'Linh',
      'gender': 'female',
      'sexual_orientation': 'homosexuality',
      'preferred_interpretation_style': 'digital_soulmate',
      'preferred_interpretation_length': 'brief',
      'selected_interest': 'spiritual',
      'birth_time_known': true,
      'birth_date': '1996-07-17',
      'birth_time': '16:00:00',
      'birth_city': 'Ho Chi Minh City',
      'timezone': 'Asia/Ho_Chi_Minh',
      'birth_latitude': 10.8231,
      'birth_longitude': 106.6297,
      'tos_accepted': true,
      'finance_disclaimer_shown': true,
    });
  });
}
