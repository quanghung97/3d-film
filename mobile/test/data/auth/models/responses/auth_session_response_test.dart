import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

void main() {
  test('parses the backend social auth response envelope', () {
    final response = AuthSessionResponse.fromJson({
      'access_token': 'access-token',
      'refresh_token': 'refresh-token',
      'token_type': 'Bearer',
      'expires_in': 3600,
      'user': {
        'user_id': 'user-1',
        'is_new_user': true,
        'has_completed_onboarding': false,
        'language': 'vi',
        'name': 'Nguyen Van A',
        'avatar_url': null,
        'access_mode': null,
      },
      'entitlement': {
        'plan': 'free',
        'preferred_interpretation_style': 'beginner_friendly',
        'preferred_interpretation_length': 'brief',
        'aha_consumed': false,
      },
    });

    final session = response.toEntity();

    expect(session.accessToken, 'access-token');
    expect(session.refreshToken, 'refresh-token');
    expect(session.user.id, 'user-1');
    expect(session.user.email, isNull);
    expect(session.user.isNewUser, isTrue);
    expect(session.user.hasCompletedOnboarding, isFalse);
    expect(session.user.language, 'vi');
    expect(session.user.accessMode, isNull);
    expect(session.isNewUser, isTrue);
    expect(session.hasCompletedOnboarding, isFalse);
    expect(session.language, 'vi');
    expect(session.entitlement.plan, 'free');
    expect(
      session.entitlement.preferredInterpretationStyle,
      OnboardingReadingVoice.beginnerFriendly,
    );
    expect(
      session.entitlement.preferredInterpretationLength,
      OnboardingReadingLengthEnum.brief,
    );
    expect(session.entitlement.ahaConsumed, isFalse);
  });
}
