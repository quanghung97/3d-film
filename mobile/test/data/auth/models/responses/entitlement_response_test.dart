import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/responses/entitlement_response.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

void main() {
  for (final entry in {
    'free': PaymentPlan.free,
    'pro': PaymentPlan.pro,
    'unknown': PaymentPlan.free,
  }.entries) {
    test('maps ${entry.key} to the canonical entitlement enum', () {
      final response = EntitlementResponse.fromJson({
        'plan': entry.key,
        'preferred_interpretation_style': 'digital_soulmate',
        'preferred_interpretation_length': 'brief',
        'aha_consumed': false,
      });
      expect(response.plan, entry.value);
      expect(response.toEntity().plan, entry.value);
    });
  }

  test('decodes every interpretation style wire value into its enum', () {
    const wireValues = <OnboardingReadingVoice, String>{
      OnboardingReadingVoice.digitalSoulmate: 'digital_soulmate',
      OnboardingReadingVoice.warmFriend: 'warm_friend',
      OnboardingReadingVoice.practicalCoach: 'practical_coach',
      OnboardingReadingVoice.classicJyotishi: 'classic_jyotishi',
      OnboardingReadingVoice.poeticStoryteller: 'poetic_storyteller',
      OnboardingReadingVoice.beginnerFriendly: 'beginner_friendly',
    };

    for (final entry in wireValues.entries) {
      final response = EntitlementResponse.fromJson({
        'plan': 'free',
        'preferred_interpretation_style': entry.value,
        'preferred_interpretation_length': 'brief',
        'aha_consumed': false,
      });

      expect(response.preferredInterpretationStyle, entry.key);
    }
  });

  test('decodes every interpretation length wire value into its enum', () {
    const wireValues = <OnboardingReadingLengthEnum, String>{
      OnboardingReadingLengthEnum.brief: 'brief',
      OnboardingReadingLengthEnum.balanced: 'balanced',
      OnboardingReadingLengthEnum.deep: 'deep',
    };

    for (final entry in wireValues.entries) {
      final response = EntitlementResponse.fromJson({
        'plan': 'free',
        'preferred_interpretation_style': 'digital_soulmate',
        'preferred_interpretation_length': entry.value,
        'aha_consumed': false,
      });

      expect(response.preferredInterpretationLength, entry.key);
    }
  });

  test(
    'rejects an unknown interpretation style instead of keeping free text',
    () {
      expect(
        () => EntitlementResponse.fromJson({
          'plan': 'free',
          'preferred_interpretation_style': 'new_backend_style',
          'preferred_interpretation_length': 'brief',
          'aha_consumed': false,
        }),
        throwsArgumentError,
      );
    },
  );

  test(
    'rejects an unknown interpretation length instead of keeping free text',
    () {
      expect(
        () => EntitlementResponse.fromJson({
          'plan': 'free',
          'preferred_interpretation_style': 'digital_soulmate',
          'preferred_interpretation_length': 'new_backend_length',
          'aha_consumed': false,
        }),
        throwsArgumentError,
      );
    },
  );
}
