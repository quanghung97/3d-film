import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/network/api_exception.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/onboarding/entities/onboarding_signature.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_checkpoint_page.dart';

void main() {
  test('maps only server checkpoints to physical onboarding pages', () {
    expect(
      OnboardingCheckpointPage.pageIndexFor(OnboardingCheckpoint.profile),
      0,
    );
    expect(
      OnboardingCheckpointPage.pageIndexFor(OnboardingCheckpoint.birthDate),
      1,
    );
    expect(
      OnboardingCheckpointPage.pageIndexFor(OnboardingCheckpoint.birthPlace),
      2,
    );
    expect(
      OnboardingCheckpointPage.pageIndexFor(
        OnboardingCheckpoint.birthTimeKnowledge,
      ),
      4,
    );
    expect(
      OnboardingCheckpointPage.pageIndexFor(OnboardingCheckpoint.birthTime),
      4,
    );
    expect(
      OnboardingCheckpointPage.pageIndexFor(OnboardingCheckpoint.preferences),
      5,
    );
    expect(
      OnboardingCheckpointPage.pageIndexFor(OnboardingCheckpoint.readingLength),
      7,
    );
    expect(
      OnboardingCheckpointPage.pageIndexFor(OnboardingCheckpoint.consent),
      8,
    );
    expect(OnboardingCheckpointPage.pageIndexFor(null), isNull);
  });

  test('requires only name and gender before Continue', () {
    const state = OnboardingState(name: 'Linh');

    expect(state.gender, isNull);
    expect(state.canContinue, isFalse);
    for (final gender in Gender.values) {
      expect(state.copyWith(gender: gender).canContinue, isTrue);
      expect(state.copyWith(name: '   ', gender: gender).canContinue, isFalse);
    }
  });

  test('resumes a submitted name and gender without orientation', () {
    final user = UserEntity(
      id: 'resumed-user',
      isNewUser: false,
      hasCompletedOnboarding: false,
      language: 'en',
      name: 'Linh',
      gender: Gender.preferNotToSay,
      profileSubmittedAt: DateTime.utc(2026, 10, 8),
    );

    expect(user.isCompleteProfileStep, isTrue);
    expect(user.computedNextRequiredCheckpoint, OnboardingCheckpoint.birthDate);
    expect(
      user.copyWith(gender: null).computedNextRequiredCheckpoint,
      OnboardingCheckpoint.profile,
    );
    expect(
      user.copyWith(name: ' ').computedNextRequiredCheckpoint,
      OnboardingCheckpoint.profile,
    );
    expect(
      user.copyWith(profileSubmittedAt: null).computedNextRequiredCheckpoint,
      OnboardingCheckpoint.profile,
    );
  });

  test('computes the next checkpoint from UserEntity data', () {
    final profile = _user(next: OnboardingCheckpoint.profile);
    final birthDate = _user(next: OnboardingCheckpoint.birthDate);
    final birthPlace = _user(next: OnboardingCheckpoint.birthPlace);
    final birthTimeKnowledge = _user(
      next: OnboardingCheckpoint.birthTimeKnowledge,
    );
    final birthTime = _user(next: OnboardingCheckpoint.birthTime);
    final preferences = _user(next: OnboardingCheckpoint.preferences);
    final readingLength = _user(next: OnboardingCheckpoint.readingLength);
    final consent = _user(next: OnboardingCheckpoint.consent);

    expect(
      profile.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.profile,
    );
    expect(
      birthDate.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.birthDate,
    );
    expect(
      birthPlace.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.birthPlace,
    );
    expect(
      birthTimeKnowledge.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.birthTimeKnowledge,
    );
    expect(
      birthTime.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.birthTime,
    );
    expect(
      preferences.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.preferences,
    );
    expect(
      readingLength.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.readingLength,
    );
    expect(
      consent.computedNextRequiredCheckpoint,
      OnboardingCheckpoint.consent,
    );
    expect(
      consent
          .copyWith(hasCompletedOnboarding: true)
          .computedNextRequiredCheckpoint,
      isNull,
    );
    expect(
      consent.copyWith(gender: null).computedNextRequiredCheckpoint,
      OnboardingCheckpoint.consent,
    );
  });

  test('validates the required data for every onboarding step', () {
    expect(const OnboardingState().canContinue, isFalse);
    expect(const OnboardingState(currentPage: 1).canContinue, isFalse);
    expect(const OnboardingState(currentPage: 1).canContinue, isFalse);
    expect(
      OnboardingState(
        currentPage: 1,
        birthDate: DateTime(1996, 7, 17),
      ).canContinue,
      isTrue,
    );
    expect(
      const OnboardingState(
        currentPage: 2,
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthLatitude: 21.0285,
      ).canContinue,
      isFalse,
    );
    expect(
      const OnboardingState(
        currentPage: 2,
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
      ).canContinue,
      isTrue,
    );
    expect(const OnboardingState(currentPage: 4).canContinue, isFalse);
    expect(
      const OnboardingState(
        currentPage: 4,
        birthTimeKnowledge: BirthTimeKnowledge.unknown,
      ).canContinue,
      isFalse,
    );
    expect(
      const OnboardingState(
        currentPage: 5,
        interests: <InterpretationDomain>[],
      ).canContinue,
      isFalse,
    );
    expect(
      const OnboardingState(
        currentPage: 5,
        interests: <InterpretationDomain>[InterpretationDomain.career],
      ).canContinue,
      isTrue,
    );
    expect(
      const OnboardingState(
        currentPage: 6,
        interests: <InterpretationDomain>[],
      ).canContinue,
      isFalse,
    );
    expect(const OnboardingState(currentPage: 8).canContinue, isFalse);
    expect(
      const OnboardingState(currentPage: 8, consentAccepted: true).canContinue,
      isTrue,
    );
  });

  test('allows journal onboarding without birth-place coordinates', () {
    const user = UserEntity(
      id: 'journal-user',
      isNewUser: false,
      hasCompletedOnboarding: false,
      language: 'vi',
      name: 'Linh',
      gender: Gender.female,
      birthCity: 'Hanoi',
      birthTimezone: 'Asia/Ho_Chi_Minh',
      birthTimeKnowledge: BirthTimeKnowledge.unknown,
      interests: [InterpretationDomain.health],
      readingVoice: ReadingVoiceEnum.practicalCoach,
      readingLength: ReadingDepthEnum.brief,
    );

    expect(user.isCompleteBirthPlaceStep, isTrue);
    expect(user.isCompleteBirthTimeStep, isTrue);
  });

  test(
    'continues without submitting when the profile matches the current user',
    () async {
      final user = _user(next: OnboardingCheckpoint.birthDate);
      final repository = _ScriptedOnboardingRepository();
      final bloc = _bloc(repository);

      bloc
        ..add(OnboardingEvent.initialized(user: user))
        ..add(const OnboardingEvent.pageChanged(0))
        ..add(const OnboardingEvent.nameChanged('Linh'))
        ..add(const OnboardingEvent.genderChanged(Gender.male))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, isEmpty);
      expect(bloc.state.currentPage, 1);

      await bloc.close();
    },
  );

  test(
    'submits a matching profile when the server still requires that checkpoint',
    () async {
      final user = _user(
        next: OnboardingCheckpoint.profile,
        name: 'Linh',
        gender: Gender.male,
      );
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          _user(next: OnboardingCheckpoint.birthDate),
        ),
      );
      final bloc = _bloc(repository);

      bloc
        ..add(OnboardingEvent.initialized(user: user))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, hasLength(1));
      expect(
        repository.submissions.single.checkpoint,
        OnboardingCheckpoint.profile,
      );

      await bloc.close();
    },
  );

  test('never submits a profile with missing gender or blank name', () async {
    final repository = _ScriptedOnboardingRepository();
    final bloc = _bloc(repository);
    addTearDown(bloc.close);
    bloc.add(const OnboardingEvent.nameChanged('Linh'));
    await _settleBloc();
    bloc.add(const OnboardingEvent.continueRequested());
    await _settleBloc();
    expect(repository.submissions, isEmpty);
    expect(bloc.state.error?.reason, AppFailureReason.validationFailed);
    bloc
      ..add(const OnboardingEvent.genderChanged(Gender.other))
      ..add(const OnboardingEvent.nameChanged('   '));
    await _settleBloc();
    bloc.add(const OnboardingEvent.continueRequested());
    await _settleBloc();
    expect(repository.submissions, isEmpty);
    expect(bloc.state.error?.reason, AppFailureReason.validationFailed);
  });

  test('submits only the active profile checkpoint', () async {
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.intermediate(
        _user(next: OnboardingCheckpoint.birthDate),
      ),
    );
    final bloc = _bloc(repository);

    bloc.add(const OnboardingEvent.nameChanged('Linh'));
    await _settleBloc();
    bloc.add(const OnboardingEvent.genderChanged(Gender.female));
    await _settleBloc();
    bloc.add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.profile);
    expect(submission.name, 'Linh');
    expect(submission.gender, Gender.female);
    expect(submission.birthDate, isNull);
    expect(bloc.state.currentPage, 1);

    await bloc.close();
  });

  test(
    'advances only to the next step after a checkpoint submission',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          _user(next: OnboardingCheckpoint.consent),
        ),
      );
      final bloc = _bloc(repository);

      await _completeProfileInputs(bloc);
      bloc.add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(bloc.state.currentPage, 1);

      await bloc.close();
    },
  );

  test('submits only the active birth-date checkpoint', () async {
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.intermediate(
        _user(next: OnboardingCheckpoint.birthPlace),
      ),
    );
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(1))
      ..add(OnboardingEvent.birthDateChanged(DateTime(1996, 7, 17)))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.birthDate);
    expect(submission.birthDate, DateTime(1996, 7, 17));
    expect(submission.name, isNull);
    expect(submission.birthCity, isNull);

    await bloc.close();
  });

  test(
    'submits canonical birthplace fields without a synthetic entity',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          _user(next: OnboardingCheckpoint.birthTimeKnowledge),
        ),
      );
      final bloc = _bloc(repository);
      const place = BirthPlaceEntity(
        placeId: 7,
        displayName: 'Hanoi, Vietnam',
        latitude: 21.0285,
        longitude: 105.8542,
        city: 'Hanoi',
        timezone: 'Europe/Paris',
      );

      bloc
        ..add(const OnboardingEvent.pageChanged(2))
        ..add(const OnboardingEvent.birthPlaceChanged(place))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      final submission = repository.submissions.single;
      expect(submission.checkpoint, OnboardingCheckpoint.birthPlace);
      expect(submission.birthCity, 'Hanoi');
      expect(submission.timezone, 'Europe/Paris');
      expect(submission.birthLatitude, place.latitude);
      expect(submission.birthLongitude, place.longitude);
      expect(submission.birthTime, isNull);

      await bloc.close();
    },
  );

  test(
    'submits and advances immediately when the birth time is unknown',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          _user(
            next: OnboardingCheckpoint.preferences,
            birthTimeKnowledge: BirthTimeKnowledge.unknown,
          ),
        ),
      );
      final bloc = _bloc(repository);

      bloc
        ..add(const OnboardingEvent.pageChanged(3))
        ..add(
          const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 9, minute: 7)),
        )
        ..add(
          const OnboardingEvent.birthTimeKnowledgeChanged(
            BirthTimeKnowledge.unknown,
          ),
        );
      await _settleBloc();

      final submission = repository.submissions.single;
      expect(submission.checkpoint, OnboardingCheckpoint.birthTimeKnowledge);
      expect(submission.birthTimeKnowledge, BirthTimeKnowledge.unknown);
      expect(submission.birthTime, isNull);
      expect(bloc.state.currentPage, 5);
      expect(bloc.state.birthTime, isNull);

      await bloc.close();
    },
  );

  test(
    'requires a chosen time and writes known before the canonical time',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (submission) async => OnboardingSubmitResult.intermediate(
          submission.checkpoint == OnboardingCheckpoint.birthTimeKnowledge
              ? _user(next: OnboardingCheckpoint.birthTime)
              : _user(
                  next: OnboardingCheckpoint.preferences,
                  birthTimeKnowledge: BirthTimeKnowledge.known,
                  birthHour: 9,
                  birthMinute: 7,
                ),
        ),
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      bloc.add(
        OnboardingEvent.initialized(
          user: _user(next: OnboardingCheckpoint.birthTimeKnowledge),
        ),
      );
      await _settleBloc();
      expect(bloc.state.currentPage, 4);
      expect(bloc.state.canContinue, isFalse);
      bloc.add(const OnboardingEvent.continueRequested());
      await _settleBloc();
      expect(repository.submissions, isEmpty);

      bloc
        ..add(
          const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 9, minute: 7)),
        )
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions.map((s) => s.checkpoint), [
        OnboardingCheckpoint.birthTimeKnowledge,
        OnboardingCheckpoint.birthTime,
      ]);
      expect(
        repository.submissions.first.birthTimeKnowledge,
        BirthTimeKnowledge.known,
      );
      expect(repository.submissions.last.birthTime, '09:07:00');
      expect(bloc.state.currentPage, 5);
    },
  );

  test('retries a rejected time without repeating saved knowledge', () async {
    var rejected = false;
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (submission) async {
        if (submission.checkpoint == OnboardingCheckpoint.birthTimeKnowledge) {
          return OnboardingSubmitResult.intermediate(
            _user(next: OnboardingCheckpoint.birthTime),
          );
        }
        if (!rejected) {
          rejected = true;
          throw StateError('temporary failure');
        }
        return OnboardingSubmitResult.intermediate(
          _user(
            next: OnboardingCheckpoint.preferences,
            birthTimeKnowledge: BirthTimeKnowledge.known,
            birthHour: 13,
            birthMinute: 0,
          ),
        );
      },
    );
    final bloc = _bloc(repository);
    addTearDown(bloc.close);
    bloc
      ..add(
        OnboardingEvent.initialized(
          user: _user(next: OnboardingCheckpoint.birthTimeKnowledge),
        ),
      )
      ..add(
        const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 13, minute: 0)),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();
    expect(bloc.state.status, AppBlocStatus.failure);
    expect(bloc.state.birthTime, const TimeOfDay(hour: 13, minute: 0));
    bloc.add(const OnboardingEvent.continueRequested());
    await _settleBloc();
    expect(repository.submissions.map((s) => s.checkpoint), [
      OnboardingCheckpoint.birthTimeKnowledge,
      OnboardingCheckpoint.birthTime,
      OnboardingCheckpoint.birthTime,
    ]);
    expect(bloc.state.currentPage, 5);
  });

  test('resumes a finished journal user at the time picker', () async {
    final bloc = _bloc(_ScriptedOnboardingRepository());
    addTearDown(bloc.close);

    bloc.add(OnboardingEvent.initialized(user: _journalUser()));
    await _settleBloc();

    expect(bloc.state.currentPage, 4);
    expect(bloc.state.birthTime, isNull);
  });

  test(
    'resumes a finished journal user without coordinates at the place',
    () async {
      final bloc = _bloc(_ScriptedOnboardingRepository());
      addTearDown(bloc.close);

      bloc.add(
        OnboardingEvent.initialized(
          user: _journalUser().copyWith(
            birthLatitude: null,
            birthLongitude: null,
          ),
        ),
      );
      await _settleBloc();

      expect(bloc.state.currentPage, 2);
    },
  );

  test(
    'verifies a finished Life Map user whose server chart is missing',
    () async {
      final unverified = _journalUser().copyWith(
        accessMode: AccessMode.lifeMap,
        birthTimeKnowledge: BirthTimeKnowledge.known,
        birthHour: 8,
        birthMinute: 30,
        hasVerifiedChart: false,
      );
      final verified = unverified.copyWith(hasVerifiedChart: true);
      final repository = _ScriptedOnboardingRepository(
        onComplete: (_) async => verified,
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      bloc.add(OnboardingEvent.initialized(user: unverified));
      await _settleBloc();

      expect(bloc.state.currentPage, 4);
      bloc
        ..add(
          const OnboardingEvent.birthTimeChanged(
            TimeOfDay(hour: 8, minute: 30),
          ),
        )
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, isEmpty);
      expect(repository.completions.single.birthTime, '08:30:00');
      expect(
        bloc.state.submitResult,
        OnboardingSubmitResult.intermediate(verified),
      );
    },
  );

  test(
    'verifies a finished journal birth time without onboarding checkpoints',
    () async {
      final verified = _journalUser().copyWith(
        accessMode: AccessMode.lifeMap,
        birthTimeKnowledge: BirthTimeKnowledge.known,
        birthHour: 9,
        birthMinute: 7,
      );
      final repository = _ScriptedOnboardingRepository(
        onComplete: (_) async => verified,
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      bloc.add(OnboardingEvent.initialized(user: _journalUser()));
      await _settleBloc();

      bloc
        ..add(
          const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 9, minute: 7)),
        )
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, isEmpty);
      expect(repository.completions, hasLength(1));
      final completion = repository.completions.single;
      expect(completion.birthTime, '09:07:00');
      expect(completion.birthCity, 'Hanoi');
      expect(completion.birthLatitude, 21.03);
      expect(completion.birthLongitude, 105.85);
      expect(bloc.state.status, AppBlocStatus.success);
      expect(
        bloc.state.submitResult,
        OnboardingSubmitResult.intermediate(verified),
      );
    },
  );

  test(
    'keeps a missing journal birthplace local until the time is verified',
    () async {
      const hanoi = BirthPlaceEntity(
        placeId: 7,
        displayName: 'Hanoi, Vietnam',
        latitude: 21.0278,
        longitude: 105.8342,
        city: 'Hanoi',
        country: 'Vietnam',
        timezone: 'Asia/Ho_Chi_Minh',
      );
      final repository = _ScriptedOnboardingRepository(
        onComplete: (_) async => _journalUser().copyWith(
          accessMode: AccessMode.lifeMap,
          birthHour: 16,
          birthMinute: 0,
        ),
      );
      final bloc = _bloc(repository);
      addTearDown(bloc.close);
      bloc.add(
        OnboardingEvent.initialized(
          user: _journalUser().copyWith(
            birthLatitude: null,
            birthLongitude: null,
          ),
        ),
      );
      await _settleBloc();

      bloc
        ..add(const OnboardingEvent.birthPlaceChanged(hanoi))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, isEmpty);
      expect(repository.completions, isEmpty);
      expect(bloc.state.currentPage, 4);

      bloc
        ..add(
          const OnboardingEvent.birthTimeChanged(
            TimeOfDay(hour: 16, minute: 0),
          ),
        )
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, isEmpty);
      final completion = repository.completions.single;
      expect(completion.birthTime, '16:00:00');
      expect(completion.birthCity, 'Hanoi');
      expect(completion.timezone, 'Asia/Ho_Chi_Minh');
      expect(completion.birthLatitude, 21.0278);
      expect(completion.birthLongitude, 105.8342);
    },
  );

  test('advances Interests locally and makes no repository request', () async {
    final repository = _ScriptedOnboardingRepository();
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(5))
      ..add(
        const OnboardingEvent.interestToggled(
          interest: InterpretationDomain.health,
        ),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    expect(repository.submissions, isEmpty);
    expect(bloc.state.interests, [InterpretationDomain.health]);
    expect(bloc.state.currentPage, 6);

    await bloc.close();
  });

  test('submits the combined preferences only from Reading Voice', () async {
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.intermediate(
        _user(
          next: OnboardingCheckpoint.readingLength,
          interests: const [InterpretationDomain.finance],
          readingVoice: ReadingVoiceEnum.practicalCoach,
        ),
      ),
    );
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(6))
      ..add(
        const OnboardingEvent.interestToggled(
          interest: InterpretationDomain.finance,
        ),
      )
      ..add(
        const OnboardingEvent.readingVoiceChanged(
          ReadingVoiceEnum.practicalCoach,
        ),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.preferences);
    expect(submission.selectedInterest, InterpretationDomain.finance);
    expect(submission.readingVoice, ReadingVoiceEnum.practicalCoach);
    expect(submission.readingLength, isNull);
    expect(bloc.state.currentPage, 7);

    await bloc.close();
  });

  test('submits only reading length from its page', () async {
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.intermediate(
        _user(next: OnboardingCheckpoint.consent),
      ),
    );
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(7))
      ..add(
        const OnboardingEvent.readingLengthChanged(ReadingDepthEnum.balanced),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.readingLength);
    expect(submission.readingLength, ReadingDepthEnum.balanced);
    expect(submission.selectedInterest, isNull);

    await bloc.close();
  });

  test('saves the final session only for consent', () async {
    final user = _completedUser();
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.finalSession(user),
    );
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(8))
      ..add(const OnboardingEvent.consentChanged(true))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.consent);
    expect(submission.tosAccepted, isTrue);
    expect(submission.financeDisclaimerShown, isTrue);
    expect(bloc.state.submitResult, OnboardingSubmitResult.finalSession(user));
    expect(bloc.state.toString(), isNot(contains('access-token-secret')));
    expect(bloc.state.toString(), isNot(contains('refresh-token-secret')));

    await bloc.close();
  });

  test('retains consent signatures when birth time is known', () async {
    const signatures = [
      OnboardingSignature(id: 's1', insight: '## H\n- a', question: 'Q?'),
    ];
    final user = _completedUser().copyWith(
      accessMode: AccessMode.lifeMap,
      birthTimeKnowledge: BirthTimeKnowledge.known,
      birthHour: 8,
      birthMinute: 30,
    );
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async =>
          OnboardingSubmitResult.finalSession(user, signatures: signatures),
    );
    final bloc = _bloc(repository)
      ..add(const OnboardingEvent.pageChanged(8))
      ..add(const OnboardingEvent.consentChanged(true))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    expect(
      bloc.state.submitResult?.whenOrNull(
        finalSession: (_, signatures) => signatures,
      ),
      signatures,
    );

    await bloc.close();
  });

  test('discards consent signatures when birth time is unknown', () async {
    const signatures = [
      OnboardingSignature(
        id: 'provisional',
        insight: 'Reading calculated from a temporary time',
        question: 'Provisional question',
      ),
    ];
    final user = _completedUser().copyWith(
      accessMode: AccessMode.lifeMap,
      birthTimeKnowledge: BirthTimeKnowledge.unknown,
      birthHour: 0,
      birthMinute: 0,
    );
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async =>
          OnboardingSubmitResult.finalSession(user, signatures: signatures),
    );
    final bloc = _bloc(repository)
      ..add(const OnboardingEvent.pageChanged(8))
      ..add(const OnboardingEvent.consentChanged(true))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final result = bloc.state.submitResult! as OnboardingSubmitFinalSession;
    expect(bloc.state.status, AppBlocStatus.success);
    expect(result.signatures, isEmpty);
    expect(result.user.accessMode, AccessMode.journal);
    expect(result.user.birthTimeKnowledge, BirthTimeKnowledge.unknown);
    expect(result.user.birthHour, isNull);
    expect(result.user.birthMinute, isNull);
    expect(bloc.state.currentUser, result.user);

    await bloc.close();
  });

  test('submits the known user snapshot with consent', () async {
    final user = _user(
      next: OnboardingCheckpoint.consent,
      name: 'Linh',
      birthDate: DateTime.utc(1996, 7, 17),
      birthCity: 'Hanoi',
      birthTimezone: 'Asia/Ho_Chi_Minh',
      birthLatitude: 21.0285,
      birthLongitude: 105.8542,
      birthTimeKnowledge: BirthTimeKnowledge.known,
      birthHour: 9,
      birthMinute: 7,
      interests: const [InterpretationDomain.finance],
      readingVoice: ReadingVoiceEnum.practicalCoach,
      readingLength: ReadingDepthEnum.balanced,
    );
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.finalSession(
        user.copyWith(hasCompletedOnboarding: true),
      ),
    );
    final bloc = _bloc(repository)
      ..add(OnboardingEvent.initialized(user: user))
      ..add(const OnboardingEvent.consentChanged(true))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.name, 'Linh');
    expect(submission.birthDate, DateTime.utc(1996, 7, 17));
    expect(submission.birthCity, 'Hanoi');
    expect(submission.timezone, 'Asia/Ho_Chi_Minh');
    expect(submission.birthLatitude, 21.0285);
    expect(submission.birthLongitude, 105.8542);
    expect(submission.birthTimeKnowledge, BirthTimeKnowledge.known);
    expect(submission.birthTime, '09:07:00');
    expect(submission.selectedInterest, InterpretationDomain.finance);
    expect(submission.readingVoice, ReadingVoiceEnum.practicalCoach);
    expect(submission.readingLength, ReadingDepthEnum.balanced);

    await bloc.close();
  });

  test(
    'does not replay consent after the repository persists the session',
    () async {
      final user = _completedUser();
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.finalSession(user),
      );
      final bloc = _bloc(repository);

      bloc
        ..add(const OnboardingEvent.pageChanged(8))
        ..add(const OnboardingEvent.consentChanged(true))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, hasLength(1));
      expect(
        bloc.state.submitResult,
        OnboardingSubmitResult.finalSession(user),
      );
      expect(bloc.state.canContinue, isFalse);

      // The remote mutation already succeeded, so the session is authoritative:
      // a local cache write failure must not strand the user on the consent
      // page with onboarding complete on the server.
      expect(bloc.state.status, AppBlocStatus.success);

      bloc.add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, hasLength(1));

      await bloc.close();
    },
  );

  test('blocks a duplicate Continue while the request is pending', () async {
    final response = Completer<OnboardingSubmitResult>();
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) => response.future,
    );
    final bloc = _bloc(repository);

    await _completeProfileInputs(bloc);
    bloc
      ..add(const OnboardingEvent.continueRequested())
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    expect(repository.submissions, hasLength(1));
    expect(bloc.state.submittingCheckpoint, OnboardingCheckpoint.profile);
    expect(bloc.state.currentPage, 0);

    final canonical = _user(
      next: OnboardingCheckpoint.birthDate,
      name: 'Canonical Linh',
      birthCity: 'Hanoi',
      birthTimezone: 'Asia/Ho_Chi_Minh',
      birthLatitude: 21.0285,
      birthLongitude: 105.8542,
      interests: const [InterpretationDomain.career],
    );
    response.complete(OnboardingSubmitResult.intermediate(canonical));
    await _settleBloc();

    expect(bloc.state.submittingCheckpoint, isNull);
    expect(bloc.state.status, AppBlocStatus.success);
    expect(bloc.state.currentPage, 1);
    expect(bloc.state.name, 'Canonical Linh');
    expect(bloc.state.birthCity, 'Hanoi');
    expect(bloc.state.birthPlace, isNull);
    expect(bloc.state.interests, [InterpretationDomain.career]);
    await bloc.close();
  });

  test('keeps the physical page on a retryable API failure', () async {
    var calls = 0;
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async {
        calls += 1;
        if (calls == 1) throw ApiException.customError();
        return OnboardingSubmitResult.intermediate(
          _user(next: OnboardingCheckpoint.birthDate),
        );
      },
    );
    final bloc = _bloc(repository);

    await _completeProfileInputs(bloc);
    bloc.add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    expect(bloc.state.status, AppBlocStatus.failure);
    expect(bloc.state.currentPage, 0);
    expect(bloc.state.error, isNotNull);

    bloc.add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    expect(repository.submissions, hasLength(2));
    expect(bloc.state.currentPage, 1);

    await bloc.close();
  });

  test(
    'clears a retryable error after navigating back to another page',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => throw ApiException.customError(),
      );
      final bloc = _bloc(repository);

      bloc
        ..add(const OnboardingEvent.pageChanged(7))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(bloc.state.status, AppBlocStatus.failure);
      expect(bloc.state.error, isNotNull);

      bloc.add(const OnboardingEvent.pageChanged(6));
      await _settleBloc();

      expect(bloc.state.currentPage, 6);
      expect(bloc.state.status, AppBlocStatus.initial);
      expect(bloc.state.error, isNull);

      await bloc.close();
    },
  );

  test(
    'advances to the canonical unknown-time preferences target immediately',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          _user(
            next: OnboardingCheckpoint.preferences,
            birthTimeKnowledge: BirthTimeKnowledge.unknown,
            interests: const [InterpretationDomain.love],
          ),
        ),
      );
      final bloc = _bloc(repository);

      bloc
        ..add(const OnboardingEvent.pageChanged(3))
        ..add(
          const OnboardingEvent.birthTimeKnowledgeChanged(
            BirthTimeKnowledge.unknown,
          ),
        );
      await _settleBloc();

      expect(bloc.state.currentPage, 5);
      expect(bloc.state.birthTime, isNull);
      expect(bloc.state.interests, [InterpretationDomain.love]);

      await bloc.close();
    },
  );

  test('resumes a known user without a time at the picker', () async {
    final bloc = _bloc(_ScriptedOnboardingRepository());

    bloc.add(
      OnboardingEvent.initialized(
        user: _user(
          next: OnboardingCheckpoint.birthTime,
          birthTimeKnowledge: BirthTimeKnowledge.known,
        ),
      ),
    );
    await _settleBloc();

    expect(bloc.state.currentPage, 4);
    expect(bloc.state.birthTime, isNull);
    expect(bloc.state.canContinue, isFalse);

    await bloc.close();
  });

  test(
    'preserves canonical later preferences after an older correction',
    () async {
      final corrected = _user(
        next: OnboardingCheckpoint.readingLength,
        name: 'Corrected Linh',
        interests: const [InterpretationDomain.finance],
        readingVoice: ReadingVoiceEnum.practicalCoach,
      );
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(corrected),
      );
      final bloc = _bloc(repository);

      bloc
        ..add(
          OnboardingEvent.initialized(
            user: _user(
              next: OnboardingCheckpoint.readingLength,
              interests: const [InterpretationDomain.finance],
              readingVoice: ReadingVoiceEnum.practicalCoach,
            ),
          ),
        )
        ..add(const OnboardingEvent.pageChanged(0))
        ..add(const OnboardingEvent.nameChanged('Corrected Linh'))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(
        repository.submissions.single.checkpoint,
        OnboardingCheckpoint.profile,
      );
      expect(bloc.state.currentPage, 1);
      expect(bloc.state.interests, [InterpretationDomain.finance]);
      expect(bloc.state.readingVoice, ReadingVoiceEnum.practicalCoach);

      await bloc.close();
    },
  );

  test(
    'keeps the preselected interest when the canonical list is still empty',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          // The backend sends an empty list, not null, before `preferences`.
          _user(next: OnboardingCheckpoint.birthDate, interests: const []),
        ),
      );
      final bloc = _bloc(repository)
        ..add(const OnboardingEvent.nameChanged('Linh'))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      // An empty canonical list means "not answered yet", so it must not wipe
      // the preselected interest and leave Continue disabled at step 6.
      expect(bloc.state.interests, [InterpretationDomain.spiritual]);

      await bloc.close();
    },
  );

  test(
    'keeps the chosen birth-time knowledge when the canonical answer is null',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          // Canonical snapshot whose birth-time-knowledge is still unanswered.
          _user(next: OnboardingCheckpoint.birthTimeKnowledge),
        ),
      );
      final bloc = _bloc(repository)
        ..add(
          const OnboardingEvent.birthTimeKnowledgeChanged(
            BirthTimeKnowledge.unknown,
          ),
        )
        ..add(const OnboardingEvent.nameChanged('Linh'))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      // A null canonical value must not overwrite the user's own answer with
      // a fabricated `known`.
      expect(bloc.state.birthTimeKnowledge, BirthTimeKnowledge.unknown);

      await bloc.close();
    },
  );

  test(
    'does not hydrate the profile name from the social email default',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          _user(next: OnboardingCheckpoint.profile, email: 'linh@example.com'),
        ),
      );
      final bloc = _bloc(repository)
        ..add(const OnboardingEvent.nameChanged('Linh'))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      // `email` is identity data, never a Profile-completion signal, so it must
      // not become the submitted display name.
      expect(bloc.state.name, isNot('linh@example.com'));

      await bloc.close();
    },
  );
}

OnboardingBloc _bloc(IOnboardingRepository repository) =>
    OnboardingBloc(repository, const NoopAnalyticsService());

Future<void> _settleBloc() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

Future<void> _completeProfileInputs(OnboardingBloc bloc) async {
  bloc.add(const OnboardingEvent.nameChanged('Linh'));
  await _settleBloc();
  bloc.add(const OnboardingEvent.genderChanged(Gender.female));
  await _settleBloc();
}

UserEntity _user({
  OnboardingCheckpoint? next,
  String? name,
  String? email,
  Gender? gender,
  DateTime? birthDate,
  String? birthCity,
  String? birthTimezone,
  double? birthLatitude,
  double? birthLongitude,
  BirthTimeKnowledge? birthTimeKnowledge,
  int? birthHour,
  int? birthMinute,
  List<InterpretationDomain>? interests,
  ReadingVoiceEnum? readingVoice,
  ReadingDepthEnum? readingLength,
}) {
  final nextIndex = next?.index ?? -1;
  bool completed(OnboardingCheckpoint checkpoint) =>
      next != null && nextIndex > checkpoint.index;
  final profileCompleted = completed(OnboardingCheckpoint.profile);
  final birthDateCompleted = completed(OnboardingCheckpoint.birthDate);
  final placeCompleted = completed(OnboardingCheckpoint.birthPlace);
  final timeKnowledgeCompleted = completed(
    OnboardingCheckpoint.birthTimeKnowledge,
  );
  final preferencesCompleted = completed(OnboardingCheckpoint.preferences);
  final readingLengthCompleted = completed(OnboardingCheckpoint.readingLength);
  final resolvedKnowledge =
      birthTimeKnowledge ??
      (next == OnboardingCheckpoint.birthTime
          ? BirthTimeKnowledge.known
          : timeKnowledgeCompleted
          ? BirthTimeKnowledge.unknown
          : null);
  final resolvedInterests =
      interests ??
      (preferencesCompleted ? const [InterpretationDomain.spiritual] : null);
  final resolvedReadingVoice =
      readingVoice ??
      (preferencesCompleted ? ReadingVoiceEnum.digitalSoulmate : null);

  return UserEntity(
    id: 'user-1',
    isNewUser: false,
    hasCompletedOnboarding: false,
    language: 'vi',
    name: name ?? (profileCompleted ? 'Linh' : null),
    email: email,
    gender: gender ?? (profileCompleted ? Gender.male : null),
    profileSubmittedAt: profileCompleted ? DateTime.utc(2026, 9, 11) : null,
    birthDate: birthDate ?? (birthDateCompleted ? DateTime.utc(1990) : null),
    birthCity: birthCity ?? (placeCompleted ? 'Hanoi' : null),
    birthTimezone:
        birthTimezone ?? (placeCompleted ? 'Asia/Ho_Chi_Minh' : null),
    birthLatitude: birthLatitude,
    birthLongitude: birthLongitude,
    birthTimeKnowledge: resolvedKnowledge,
    birthHour:
        birthHour ??
        (preferencesCompleted && resolvedKnowledge == BirthTimeKnowledge.known
            ? 8
            : null),
    birthMinute:
        birthMinute ??
        (preferencesCompleted && resolvedKnowledge == BirthTimeKnowledge.known
            ? 30
            : null),
    interests: resolvedInterests,
    readingVoice: resolvedReadingVoice,
    readingLength:
        readingLength ??
        (readingLengthCompleted ? ReadingDepthEnum.brief : null),
    nextRequiredCheckpoint: next,
  );
}

/// A user who finished the retired journal onboarding with an unknown time.
UserEntity _journalUser() => UserEntity(
  id: 'journal-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'vi',
  accessMode: AccessMode.journal,
  name: 'Linh',
  gender: Gender.female,
  profileSubmittedAt: DateTime.utc(2026, 9, 11),
  birthDate: DateTime.utc(1990),
  birthCity: 'Hanoi',
  birthTimezone: 'Asia/Ho_Chi_Minh',
  birthLatitude: 21.03,
  birthLongitude: 105.85,
  birthTimeKnowledge: BirthTimeKnowledge.unknown,
  interests: const [InterpretationDomain.spiritual],
  readingVoice: ReadingVoiceEnum.digitalSoulmate,
  readingLength: ReadingDepthEnum.brief,
  consentAccepted: true,
);

UserEntity _completedUser() => _user(
  name: 'Linh',
).copyWith(hasCompletedOnboarding: true, nextRequiredCheckpoint: null);

final class _ScriptedOnboardingRepository implements IOnboardingRepository {
  _ScriptedOnboardingRepository({this.onSubmit, this.onComplete});

  final Future<OnboardingSubmitResult> Function(
    OnboardingCheckpointSubmission submission,
  )?
  onSubmit;
  final Future<UserEntity> Function(BirthTimeCompletion completion)? onComplete;
  final submissions = <OnboardingCheckpointSubmission>[];
  final completions = <BirthTimeCompletion>[];

  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) {
    completions.add(completion);
    return onComplete?.call(completion) ??
        Future<UserEntity>.error(StateError('Unexpected completion'));
  }

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) {
    submissions.add(submission);
    return onSubmit?.call(submission) ??
        Future<OnboardingSubmitResult>.error(StateError('Unexpected request'));
  }
}
