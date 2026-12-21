import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/auth/models/local/user_local.dart';
import 'package:astara/data/auth/models/responses/auth_user_response.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('preserves device timezone independently of the birthplace zone', () {
    final user = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'vi',
      'timezone': 'America/New_York',
      'birth_timezone': 'Asia/Ho_Chi_Minh',
    }).toEntity();
    final cached = UserLocal.fromEntity(user).toJson();

    expect(user.timezone, 'America/New_York');
    expect(cached['timezone'], 'America/New_York');
    expect(user.birthTimezone, 'Asia/Ho_Chi_Minh');
  });

  test(
    'keeps absent and explicit-null device zones unknown in old responses',
    () {
      for (final field in [
        <String, dynamic>{},
        {'timezone': null},
      ]) {
        final response = AuthUserResponse.fromJson({
          'user_id': 'user-1',
          'is_new_user': false,
          'has_completed_onboarding': false,
          'language': 'vi',
          'birth_timezone': 'Asia/Ho_Chi_Minh',
          ...field,
        });

        expect(response.timezone, isNull);
        expect(response.toEntity().timezone, isNull);
        expect(response.toEntity().birthTimezone, 'Asia/Ho_Chi_Minh');
      }
    },
  );

  test('copying device timezone preserves the independent birthplace zone', () {
    final user = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'vi',
      'timezone': 'America/New_York',
      'birth_timezone': 'Asia/Ho_Chi_Minh',
    }).toEntity();
    final updated = user.copyWith(timezone: 'Europe/Paris');

    expect(updated.timezone, 'Europe/Paris');
    expect(updated.birthTimezone, user.birthTimezone);
    expect(updated.copyWith(timezone: null).timezone, isNull);
    expect(user.timezone, 'America/New_York');
  });

  test('ignores obsolete orientation while preserving gender validation', () {
    final user = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'en',
      'name': 'Linh',
      'gender': 'prefer_not_to_say',
      'profile_submitted_at': '2026-10-08T00:00:00Z',
      'sexual_orientation': 'retired-value',
    }).toEntity();
    expect(user.gender, Gender.preferNotToSay);
    expect(user.isCompleteProfileStep, isTrue);
  });

  test('maps every canonical resume field and preserves nulls', () {
    final response = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'vi',
      'email': 'linh@example.com',
      'name': 'Linh',
      'name_source': 'onboarding',
      'avatar_url': null,
      'mode': 'vedic',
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
      'has_journal_pin': true,
      'consent_accepted': false,
      'profile_submitted_at': '2026-09-11T03:00:00.000Z',
      'last_submitted_checkpoint': 'birthDate',
      'next_required_checkpoint': 'birthPlace',
    });
    final user = response.toEntity();

    expect(user.email, 'linh@example.com');
    expect(user.nameSource.toString(), 'UserNameSource.onboarding');
    expect(user.profileSubmittedAt, DateTime.parse('2026-09-11T03:00:00.000Z'));
    expect(
      user.lastSubmittedCheckpoint.toString(),
      'OnboardingCheckpoint.birthDate',
    );
    expect(
      user.nextRequiredCheckpoint.toString(),
      'OnboardingCheckpoint.birthPlace',
    );
    expect(user.birthCity, 'Hanoi');
    expect(user.birthTimezone, 'Asia/Ho_Chi_Minh');
    expect(user.birthLatitude, 21.0285);
    expect(user.birthLongitude, 105.8542);
    expect(user.birthHour, 16);
    expect(user.birthMinute, 0);
    expect(user.interests, [InterpretationDomain.career]);
    expect(user.plan == PaymentPlan.pro, isTrue);
    expect(user.hasJournalPin, isTrue);
    expect(user.consentAccepted, isFalse);
    expect(user.avatarUrl, isNull);
    expect(user.mode, AstrologyMode.vedic);
  });

  test('uses exactly the F02 closed profile and interest values', () {
    expect(Gender.values.map((value) => value.name), [
      'male',
      'female',
      'other',
      'preferNotToSay',
    ]);
    // `onboardingValues`, not `values`: the enum also carries `summary`, which
    // is a life-map tab rather than one of F02's closed interest choices.
    expect(InterpretationDomain.onboardingValues.map((value) => value.name), [
      'health',
      'career',
      'finance',
      'love',
      'spiritual',
    ]);
  });

  test('maps access mode from its stable wire value to the domain enum', () {
    final response = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': true,
      'language': 'en',
      'access_mode': 'life_map',
    });

    expect(response.accessMode, AccessMode.lifeMap);
    expect(response.toEntity().accessMode, AccessMode.lifeMap);
  });

  test('fails fast when access mode is unsupported', () {
    expect(
      () => AuthUserResponse.fromJson({
        'user_id': 'user-1',
        'is_new_user': false,
        'has_completed_onboarding': true,
        'language': 'en',
        'access_mode': 'unsupported',
      }),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('fails fast when a response contains an unsupported closed enum', () {
    expect(
      () => AuthUserResponse.fromJson({
        'user_id': 'user-1',
        'is_new_user': false,
        'has_completed_onboarding': false,
        'language': 'vi',
        'gender': 'unsupported',
      }),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('fails fast for every unknown optional auth/onboarding enum', () {
    Map<String, dynamic> base() => {
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'vi',
    };

    for (final field in const [
      'name_source',
      'access_mode',
      'gender',
      'birth_time_knowledge',
      'interests',
      'reading_voice',
      'reading_length',
      'last_submitted_checkpoint',
      'next_required_checkpoint',
      'mode',
    ]) {
      final json = base();
      json[field] = field == 'interests' ? ['future-value'] : 'future-value';
      expect(
        () => AuthUserResponse.fromJson(json),
        throwsA(isA<ArgumentError>()),
        reason: '$field must not silently acquire a different meaning',
      );
    }
  });

  test('keeps absent and explicit-null optional enums null', () {
    final absent = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'vi',
    });
    final explicitNull = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'vi',
      'access_mode': null,
      'next_required_checkpoint': null,
    });

    expect(absent.accessMode, isNull);
    expect(absent.nextRequiredCheckpoint, isNull);
    expect(explicitNull.accessMode, isNull);
    expect(explicitNull.nextRequiredCheckpoint, isNull);
  });

  test('maps the optional journal PIN status into the user entity', () {
    final withoutPin = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': true,
      'language': 'vi',
      'has_journal_pin': false,
    });
    final unknown = AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': true,
      'language': 'vi',
    });

    expect(withoutPin.toEntity().hasJournalPin, isFalse);
    expect(unknown.toEntity().hasJournalPin, isNull);
  });

  test('maps the optional verified chart status into the user entity', () {
    AuthUserResponse parse(Object? value) => AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': true,
      'language': 'vi',
      'has_verified_chart': ?value,
    });

    expect(parse(true).toEntity().hasVerifiedChart, isTrue);
    expect(parse(false).toEntity().hasVerifiedChart, isFalse);
    expect(parse(null).toEntity().hasVerifiedChart, isNull);
  });
}
