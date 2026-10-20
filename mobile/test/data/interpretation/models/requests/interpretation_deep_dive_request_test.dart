import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';

void main() {
  for (final language in [ConversationLanguage.en, ConversationLanguage.vi]) {
    test('serializes the explicit ${language.wireValue} content language', () {
      final request = InterpretationDeepDiveRequest(
        domain: InterpretationDomain.health,
        personaId: ConversationPersona.digitalSoulmate,
        language: language,
      );

      expect(request.toJson(), {
        'domain': 'health',
        'personaId': 'digital-soulmate',
        'language': language.wireValue,
      });
    });

    test(
      'uses the explicit language instead of the saved account language',
      () {
        final request = InterpretationDeepDiveRequest.fromUser(
          InterpretationDomain.career,
          userEntity: const UserEntity(
            id: '',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'fr',
          ),
          language: language,
        );

        expect(request.toJson(), {
          'domain': 'career',
          'personaId': 'digital-soulmate',
          'language': language.wireValue,
        });
      },
    );
  }

  test('retains explicit legacy scoped query serialization', () {
    const request = InterpretationDeepDiveRequest(
      domain: InterpretationDomain.health,
      personaId: ConversationPersona.digitalSoulmate,
      scope: InterpretationTimeScope.month,
      date: '2026-09-22',
    );
    expect(request.toJson(), {
      'domain': 'health',
      'personaId': 'digital-soulmate',
      'scope': 'month',
      'date': '2026-09-22',
    });
  });

  test('omits scope and date for a domain reading', () {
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
    );

    expect(request.toJson(), {
      'domain': 'career',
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
      );

      expect(request.toJson(), {
        'domain': 'finance',
        'mode': 'western',
        'personaId': 'digital-soulmate',
      });
    },
  );
}
