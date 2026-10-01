import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('serializes the fixed day scope and local calendar date', () {
    final request = InterpretationDeepDiveRequest.fromUser(
      InterpretationDomain.career,
      userEntity: const UserEntity(
        readingVoice: ReadingVoiceEnum.beginnerFriendly,
        readingLength: ReadingDepthEnum.brief,
        id: '',
        isNewUser: false,
        hasCompletedOnboarding: true,
        language: '',
      ),
      now: DateTime(2026, 9, 22, 23, 59),
    );

    expect(request.toJson(), {
      'domain': 'career',
      'scope': 'day',
      'date': '2026-09-22',
      'personaId': 'beginner-friendly',
    });
  });

  test(
    'serializes a supported astrology mode when the user has selected one',
    () {
      final request = InterpretationDeepDiveRequest.fromUser(
        InterpretationDomain.finance,
        userEntity: const UserEntity(
          mode: AstrologyMode.western,
          id: '',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: '',
        ),
        now: DateTime(2026, 9, 22),
      );

      expect(request.toJson(), {
        'domain': 'finance',
        'scope': 'day',
        'date': '2026-09-22',
        'mode': 'western',
        'personaId': 'digital-soulmate',
      });
    },
  );
}
