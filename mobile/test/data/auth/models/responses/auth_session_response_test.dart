import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

void main() {
  test('redacts credentials from response and mapped-session diagnostics', () {
    final response = AuthSessionResponse.fromJson({
      'access_token': 'access-token-secret',
      'refresh_token': 'refresh-token-secret',
      'token_type': 'Bearer',
      'expires_in': 3600,
      'user': {
        'user_id': 'user-1',
        'is_new_user': false,
        'has_completed_onboarding': true,
        'language': 'en',
      },
      'entitlement': {
        'plan': 'free',
        'preferred_interpretation_style': 'digital_soulmate',
        'preferred_interpretation_length': 'brief',
        'aha_consumed': false,
      },
    });

    expect(response.toString(), isNot(contains('access-token-secret')));
    expect(response.toString(), isNot(contains('refresh-token-secret')));
    expect(
      response.toEntity().toString(),
      isNot(contains('access-token-secret')),
    );
    expect(
      response.toEntity().toString(),
      isNot(contains('refresh-token-secret')),
    );
  });

  test('maps the raw final session with the complete canonical user', () {
    final response = AuthSessionResponse.fromJson({
      'access_token': 'access-token',
      'refresh_token': 'refresh-token',
      'token_type': 'Bearer',
      'expires_in': 3600,
      'user': {
        'user_id': 'user-1',
        'is_new_user': true,
        'has_completed_onboarding': true,
        'language': 'vi',
        'email': 'linh@example.com',
        'name': 'Linh',
        'name_source': 'onboarding',
        'avatar_url': null,
        'access_mode': null,
        'gender': 'female',
        'sexual_orientation': null,
        'birth_date': '1996-07-17',
        'birth_city': 'Hanoi',
        'birth_timezone': 'Asia/Ho_Chi_Minh',
        'birth_latitude': 21.0285,
        'birth_longitude': 105.8542,
        'birth_time_knowledge': 'known',
        'birth_hour': 16,
        'birth_minute': 0,
        'interests': ['career'],
        'reading_voice': 'beginner_friendly',
        'reading_length': 'brief',
        'is_pro': true,
        'consent_accepted': true,
        'profile_submitted_at': '2026-09-11T03:00:00.000Z',
        'last_submitted_checkpoint': 'consent',
        'next_required_checkpoint': null,
      },
      'entitlement': {
        'plan': 'free',
        'preferred_interpretation_style': 'beginner_friendly',
        'preferred_interpretation_length': 'brief',
        'aha_consumed': false,
      },
    });

    final session = response.toEntity();

    expect(session.user.id, 'user-1');
    final user = session.user;
    expect(user.email, 'linh@example.com');
    expect(user.nameSource.toString(), 'UserNameSource.onboarding');
    expect(session.user.isNewUser, isTrue);
    expect(session.user.hasCompletedOnboarding, isTrue);
    expect(session.user.language, 'vi');
    expect(session.user.accessMode, isNull);
    expect(user.birthCity, 'Hanoi');
    expect(user.birthTimezone, 'Asia/Ho_Chi_Minh');
    expect(user.profileSubmittedAt, DateTime.parse('2026-09-11T03:00:00.000Z'));
    expect(
      user.lastSubmittedCheckpoint.toString(),
      'OnboardingCheckpoint.consent',
    );
    expect(user.nextRequiredCheckpoint, isNull);
    expect(user.plan == PaymentPlan.pro, isTrue);
    expect(user.consentAccepted, isTrue);
    expect(session.entitlement.plan, PaymentPlan.free);
    expect(
      session.entitlement.preferredInterpretationStyle,
      ReadingVoiceEnum.beginnerFriendly,
    );
    expect(
      session.entitlement.preferredInterpretationLength,
      ReadingDepthEnum.brief,
    );
    expect(session.entitlement.ahaConsumed, isFalse);
  });
}
