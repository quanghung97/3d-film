import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/auth/models/local/user_local.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('round-trips the saved chart mode and keeps legacy default Western', () {
    for (final mode in AstrologyMode.values) {
      final entity = UserEntity.empty().copyWith(id: 'owner', mode: mode);
      final json = UserLocal.fromEntity(entity).toJson();
      expect(json['mode'], mode.name);
      expect(UserLocal.fromJson(json).toEntity().mode, mode);
    }
    final legacy = UserLocal.fromJson({'id': 'owner'}).toEntity();
    expect(legacy.mode, isNull);
    expect(legacy.astrologyMode, AstrologyMode.western);
  });

  test(
    'round-trips distinct device and birthplace timezones in cache JSON',
    () {
      final cached = UserLocal.fromJson({
        'id': 'user-1',
        'timezone': 'America/New_York',
        'birth_timezone': 'Asia/Ho_Chi_Minh',
      });
      final roundTripped = UserLocal.fromEntity(cached.toEntity()).toJson();

      expect(roundTripped['timezone'], 'America/New_York');
      expect(roundTripped['birth_timezone'], 'Asia/Ho_Chi_Minh');
    },
  );

  test('keeps old cache JSON device timezone unknown, not the birth zone', () {
    final user = UserLocal.fromJson({
      'id': 'user-1',
      'birth_timezone': 'Asia/Ho_Chi_Minh',
    }).toEntity();
    final cached = UserLocal.fromEntity(user).toJson();

    expect(cached['timezone'], isNull);
    expect(user.birthTimezone, 'Asia/Ho_Chi_Minh');
  });

  test(
    'drops obsolete orientation from cached JSON and resumes the profile',
    () {
      final local = UserLocal.fromJson({
        'id': 'user-1',
        'name': 'Linh',
        'gender': 'other',
        'profile_submitted_at': '2026-10-08T00:00:00Z',
        'sexual_orientation': 'retired-value',
      });
      expect(local.toJson(), isNot(contains('sexual_orientation')));
      expect(local.toEntity().isCompleteProfileStep, isTrue);
      expect(
        local.toEntity().computedNextRequiredCheckpoint,
        OnboardingCheckpoint.birthDate,
      );
    },
  );

  test('losslessly round-trips every canonical onboarding resume field', () {
    final entity = UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: false,
      language: 'vi',
      accessMode: AccessMode.journal,
      email: 'linh@example.com',
      name: 'Linh',
      nameSource: UserNameSource.onboarding,
      avatarUrl: 'https://example.com/linh.png',
      gender: Gender.other,
      birthDate: DateTime.utc(1996, 7, 17),
      birthCity: 'Hanoi',
      birthTimezone: 'Asia/Ho_Chi_Minh',
      birthLatitude: 21.0285,
      birthLongitude: 105.8542,
      birthTimeKnowledge: BirthTimeKnowledge.known,
      birthHour: 16,
      birthMinute: 0,
      interests: const [InterpretationDomain.career],
      readingVoice: ReadingVoiceEnum.beginnerFriendly,
      readingLength: ReadingDepthEnum.brief,
      plan: PaymentPlan.pro,
      profileSubmittedAt: DateTime.utc(2026, 9, 11, 3),
      lastSubmittedCheckpoint: OnboardingCheckpoint.birthDate,
      nextRequiredCheckpoint: OnboardingCheckpoint.birthPlace,
      hasJournalPin: true,
      hasVerifiedChart: false,
    );
    final local = UserLocal.fromEntity(entity);
    final roundTripped = UserLocal.fromJson(local.toJson()).toEntity();

    expect(roundTripped, entity);
    expect(local.toJson()['name_source'], 'onboarding');
    expect(local.toJson()['access_mode'], 'journal');
    expect(local.toJson()['birth_city'], 'Hanoi');
    expect(local.toJson()['next_required_checkpoint'], 'birthPlace');
    expect(local.toJson()['is_pro'], isTrue);
    expect(local.toJson()['has_journal_pin'], isTrue);
    expect(local.toJson()['has_verified_chart'], isFalse);
  });

  test('serializes every nullable canonical resume field as null', () {
    const entity = UserEntity(
      id: 'user-1',
      isNewUser: false,
      hasCompletedOnboarding: false,
      language: 'en',
    );
    final local = UserLocal.fromEntity(entity);
    final json = local.toJson();

    for (final key in [
      'timezone',
      'access_mode',
      'email',
      'name',
      'name_source',
      'avatar_url',
      'gender',
      'birth_date',
      'birth_city',
      'birth_timezone',
      'birth_latitude',
      'birth_longitude',
      'birth_time_knowledge',
      'birth_hour',
      'birth_minute',
      'interests',
      'reading_voice',
      'reading_length',
      'profile_submitted_at',
      'last_submitted_checkpoint',
      'next_required_checkpoint',
      'has_journal_pin',
      'has_verified_chart',
    ]) {
      expect(json, containsPair(key, isNull));
    }

    expect(UserLocal.fromJson(json).toEntity(), entity);
  });

  test(
    'uses compatible defaults for cached users saved before these fields',
    () {
      final user = UserLocal.fromJson({'id': 'user-1'});

      expect(user.toEntity().isNewUser, isFalse);
      expect(user.toEntity().hasCompletedOnboarding, isFalse);
      expect(user.toEntity().language, 'en');
      expect(user.timezone, isNull);
      expect(user.toEntity().timezone, isNull);
      expect(user.toEntity().accessMode, isNull);
      expect(user.toEntity().hasJournalPin, isNull);
      expect(user.toEntity().hasVerifiedChart, isNull);
    },
  );
}
