import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/onboarding/models/requests/onboarding_checkpoint_request.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('serializes exactly the fields owned by each checkpoint', () {
    final expectations = <OnboardingCheckpoint, Map<String, dynamic>>{
      OnboardingCheckpoint.profile: {
        'checkpoint': 'profile',
        'name': 'Linh',
        'gender': 'other',
      },
      OnboardingCheckpoint.birthDate: {
        'checkpoint': 'birthDate',
        'birth_date': '1996-07-17',
      },
      OnboardingCheckpoint.birthPlace: {
        'checkpoint': 'birthPlace',
        'birth_city': 'Ho Chi Minh City',
        'timezone': 'Asia/Ho_Chi_Minh',
        'birth_latitude': 10.8231,
        'birth_longitude': 106.6297,
      },
      OnboardingCheckpoint.birthTimeKnowledge: {
        'checkpoint': 'birthTimeKnowledge',
        'birth_time_knowledge': 'known',
      },
      OnboardingCheckpoint.birthTime: {
        'checkpoint': 'birthTime',
        'birth_time': '09:07:00',
      },
      OnboardingCheckpoint.preferences: {
        'checkpoint': 'preferences',
        'selected_interest': 'spiritual',
        'reading_voice': 'beginner_friendly',
      },
      OnboardingCheckpoint.readingLength: {
        'checkpoint': 'readingLength',
        'reading_length': 'deep',
      },
      OnboardingCheckpoint.consent: {
        'checkpoint': 'consent',
        'name': 'Linh',
        'gender': 'other',
        'birth_date': '1996-07-17',
        'birth_city': 'Ho Chi Minh City',
        'timezone': 'Asia/Ho_Chi_Minh',
        'birth_latitude': 10.8231,
        'birth_longitude': 106.6297,
        'birth_time_knowledge': 'known',
        'birth_time': '09:07:00',
        'selected_interest': 'spiritual',
        'reading_voice': 'beginner_friendly',
        'reading_length': 'deep',
        'tos_accepted': true,
        'finance_disclaimer_shown': true,
      },
    };

    for (final entry in expectations.entries) {
      final request = OnboardingCheckpointRequest.fromSubmission(
        _submission(entry.key),
      );

      expect(request.toJson(), entry.value, reason: '${entry.key} request');
    }
  });

  test('consent omits orientation rather than emitting null or a value', () {
    final json = OnboardingCheckpointRequest.fromSubmission(
      _submission(OnboardingCheckpoint.consent),
    ).toJson();
    expect(json, isNot(contains('sexual_orientation')));
    expect(json['gender'], 'other');
  });

  test('never exposes an independent interests checkpoint', () {
    expect(
      OnboardingCheckpoint.values.map((checkpoint) => checkpoint.name),
      isNot(contains('interests')),
    );
  });

  test(
    'preserves the declared checkpoint instead of inferring another one',
    () {
      final request = OnboardingCheckpointRequest.fromSubmission(
        _submission(OnboardingCheckpoint.birthTime),
      );

      expect(request.toJson()['checkpoint'], 'birthTime');
      expect(request.toJson().containsKey('birth_date'), isFalse);
    },
  );

  test('emits null gender but never the removed orientation key', () {
    const submission = OnboardingCheckpointSubmission(
      checkpoint: OnboardingCheckpoint.profile,
      name: 'Linh',
    );

    expect(OnboardingCheckpointRequest.fromSubmission(submission).toJson(), {
      'checkpoint': 'profile',
      'name': 'Linh',
      'gender': null,
    });
  });

  test('passes a canonical birth time through as HH:mm:ss', () {
    const submission = OnboardingCheckpointSubmission(
      checkpoint: OnboardingCheckpoint.birthTime,
      birthTime: '09:07:00',
    );

    expect(OnboardingCheckpointRequest.fromSubmission(submission).toJson(), {
      'checkpoint': 'birthTime',
      'birth_time': '09:07:00',
    });
  });
}

OnboardingCheckpointSubmission _submission(OnboardingCheckpoint checkpoint) {
  return OnboardingCheckpointSubmission(
    checkpoint: checkpoint,
    name: 'Linh',
    gender: Gender.other,
    birthDate: DateTime(1996, 7, 17),
    birthCity: 'Ho Chi Minh City',
    timezone: 'Asia/Ho_Chi_Minh',
    birthLatitude: 10.8231,
    birthLongitude: 106.6297,
    birthTimeKnowledge: BirthTimeKnowledge.known,
    birthTime: '09:07:00',
    selectedInterest: InterpretationDomain.spiritual,
    readingVoice: ReadingVoiceEnum.beginnerFriendly,
    readingLength: ReadingDepthEnum.deep,
    tosAccepted: true,
    financeDisclaimerShown: true,
  );
}
