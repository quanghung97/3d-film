import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/entitlement_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_checkpoint_page.dart';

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
      3,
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

  test('keeps profile choices nullable while a name enables Continue', () {
    const state = OnboardingState(name: 'Linh');

    expect(state.gender, isNull);
    expect(state.sexualOrientation, isNull);
    expect(state.canContinue, isTrue);
  });

  test('submits only the active profile checkpoint', () async {
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.intermediate(
        _user(next: OnboardingCheckpoint.birthDate),
      ),
    );
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.nameChanged('Linh'))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.profile);
    expect(submission.name, 'Linh');
    expect(submission.gender, isNull);
    expect(submission.birthDate, isNull);
    expect(bloc.state.currentPage, 1);

    await bloc.close();
  });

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
      );

      bloc
        ..add(const OnboardingEvent.pageChanged(2))
        ..add(const OnboardingEvent.birthPlaceChanged(place))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      final submission = repository.submissions.single;
      expect(submission.checkpoint, OnboardingCheckpoint.birthPlace);
      expect(submission.birthCity, 'Hanoi');
      expect(submission.timezone, AppConstants.onboardingDefaultTimezone);
      expect(submission.birthLatitude, place.latitude);
      expect(submission.birthLongitude, place.longitude);
      expect(submission.birthTime, isNull);

      await bloc.close();
    },
  );

  test('submits the birth-time knowledge checkpoint', () async {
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
        const OnboardingEvent.birthTimeKnowledgeChanged(
          BirthTimeKnowledge.unknown,
        ),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.birthTimeKnowledge);
    expect(submission.birthTimeKnowledge, BirthTimeKnowledge.unknown);
    expect(submission.birthTime, isNull);
    expect(bloc.state.currentPage, 5);

    await bloc.close();
  });

  test('submits a known birth time in canonical HH:mm:ss form', () async {
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.intermediate(
        _user(next: OnboardingCheckpoint.preferences),
      ),
    );
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(4))
      ..add(
        const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 9, minute: 7)),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.birthTime);
    expect(submission.birthTime, '09:07:00');
    expect(submission.birthTimeKnowledge, isNull);

    await bloc.close();
  });

  test(
    'submits an unknown choice from the exact-time picker as birth-time knowledge',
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
        ..add(const OnboardingEvent.pageChanged(4))
        ..add(
          const OnboardingEvent.birthTimeKnowledgeChanged(
            BirthTimeKnowledge.unknown,
          ),
        );
      await _settleBloc();

      expect(bloc.state.birthTime, isNull);
      expect(bloc.state.canContinue, isTrue);

      bloc.add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      final submission = repository.submissions.single;
      expect(submission.checkpoint, OnboardingCheckpoint.birthTimeKnowledge);
      expect(submission.birthTimeKnowledge, BirthTimeKnowledge.unknown);
      expect(submission.birthTime, isNull);
      expect(bloc.state.currentPage, 5);

      await bloc.close();
    },
  );

  test('advances Interests locally and makes no repository request', () async {
    final repository = _ScriptedOnboardingRepository();
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(5))
      ..add(
        const OnboardingEvent.interestToggled(
          interest: OnboardingInterest.health,
        ),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    expect(repository.submissions, isEmpty);
    expect(bloc.state.interests, [OnboardingInterest.health]);
    expect(bloc.state.currentPage, 6);

    await bloc.close();
  });

  test('submits the combined preferences only from Reading Voice', () async {
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.intermediate(
        _user(
          next: OnboardingCheckpoint.readingLength,
          interests: const [OnboardingInterest.finance],
          readingVoice: OnboardingReadingVoice.practicalCoach,
        ),
      ),
    );
    final bloc = _bloc(repository);

    bloc
      ..add(const OnboardingEvent.pageChanged(6))
      ..add(
        const OnboardingEvent.interestToggled(
          interest: OnboardingInterest.finance,
        ),
      )
      ..add(
        const OnboardingEvent.readingVoiceChanged(
          OnboardingReadingVoice.practicalCoach,
        ),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.preferences);
    expect(submission.selectedInterest, OnboardingInterest.finance);
    expect(submission.readingVoice, OnboardingReadingVoice.practicalCoach);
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
        const OnboardingEvent.readingLengthChanged(
          OnboardingReadingLengthEnum.balanced,
        ),
      )
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.readingLength);
    expect(submission.readingLength, OnboardingReadingLengthEnum.balanced);
    expect(submission.selectedInterest, isNull);

    await bloc.close();
  });

  test('saves the final session only for consent', () async {
    final store = _TrackingLocalAuthSessionStore();
    final session = _session();
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.finalSession(session),
    );
    final bloc = _bloc(repository, store: store);

    bloc
      ..add(const OnboardingEvent.pageChanged(8))
      ..add(const OnboardingEvent.consentChanged(true))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    final submission = repository.submissions.single;
    expect(submission.checkpoint, OnboardingCheckpoint.consent);
    expect(submission.tosAccepted, isTrue);
    expect(submission.financeDisclaimerShown, isTrue);
    expect(store.savedSessions, [session]);
    expect(
      bloc.state.submitResult,
      OnboardingSubmitResult.finalSession(session),
    );

    await bloc.close();
  });

  test('does not replay consent when final-session cache save fails', () async {
    final session = _session();
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) async => OnboardingSubmitResult.finalSession(session),
    );
    final store = _TrackingLocalAuthSessionStore(failSaves: true);
    final bloc = _bloc(repository, store: store);

    bloc
      ..add(const OnboardingEvent.pageChanged(8))
      ..add(const OnboardingEvent.consentChanged(true))
      ..add(const OnboardingEvent.continueRequested());
    await _settleBloc();

    expect(repository.submissions, hasLength(1));
    expect(store.savedSessions, [session]);
    expect(
      bloc.state.submitResult,
      OnboardingSubmitResult.finalSession(session),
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
  });

  test('blocks a duplicate Continue while the request is pending', () async {
    final response = Completer<OnboardingSubmitResult>();
    final repository = _ScriptedOnboardingRepository(
      onSubmit: (_) => response.future,
    );
    final store = _TrackingLocalAuthSessionStore();
    final bloc = _bloc(repository, store: store);

    bloc
      ..add(const OnboardingEvent.nameChanged('Linh'))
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
      interests: const [OnboardingInterest.career],
    );
    response.complete(OnboardingSubmitResult.intermediate(canonical));
    await _settleBloc();

    expect(bloc.state.submittingCheckpoint, isNull);
    expect(bloc.state.status, AppBlocStatus.success);
    expect(bloc.state.currentPage, 1);
    expect(bloc.state.name, 'Canonical Linh');
    expect(bloc.state.birthCity, 'Hanoi');
    expect(bloc.state.birthPlace, isNull);
    expect(bloc.state.interests, [OnboardingInterest.career]);
    expect(store.updatedUsers, [canonical]);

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

    bloc
      ..add(const OnboardingEvent.nameChanged('Linh'))
      ..add(const OnboardingEvent.continueRequested());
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
    'keeps a returned canonical snapshot in memory when cache update fails',
    () async {
      final canonical = _user(
        next: OnboardingCheckpoint.birthDate,
        name: 'Linh',
      );
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(canonical),
      );
      final store = _TrackingLocalAuthSessionStore(failUpdates: true);
      final bloc = _bloc(repository, store: store);

      bloc
        ..add(const OnboardingEvent.nameChanged('Linh'))
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(repository.submissions, hasLength(1));
      expect(store.updatedUsers, isEmpty);
      expect(bloc.state.name, 'Linh');
      expect(bloc.state.currentPage, 1);
      expect(bloc.state.status, AppBlocStatus.success);

      await bloc.close();
    },
  );

  test(
    'skips the picker after the canonical unknown-time preferences target',
    () async {
      final repository = _ScriptedOnboardingRepository(
        onSubmit: (_) async => OnboardingSubmitResult.intermediate(
          _user(
            next: OnboardingCheckpoint.preferences,
            birthTimeKnowledge: BirthTimeKnowledge.unknown,
            interests: const [OnboardingInterest.love],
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
        )
        ..add(const OnboardingEvent.continueRequested());
      await _settleBloc();

      expect(bloc.state.currentPage, 5);
      expect(bloc.state.birthTime, isNull);
      expect(bloc.state.interests, [OnboardingInterest.love]);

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
    expect(bloc.state.birthTime, AppConstants.onboardingDefaultBirthTime);
    expect(bloc.state.birthTimePeriod, AppTimePickerPeriod.pm);

    await bloc.close();
  });

  test(
    'preserves canonical later preferences after an older correction',
    () async {
      final corrected = _user(
        next: OnboardingCheckpoint.readingLength,
        name: 'Corrected Linh',
        interests: const [OnboardingInterest.finance],
        readingVoice: OnboardingReadingVoice.practicalCoach,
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
              interests: const [OnboardingInterest.finance],
              readingVoice: OnboardingReadingVoice.practicalCoach,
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
      expect(bloc.state.currentPage, 7);
      expect(bloc.state.interests, [OnboardingInterest.finance]);
      expect(bloc.state.readingVoice, OnboardingReadingVoice.practicalCoach);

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
      expect(bloc.state.interests, [OnboardingInterest.spiritual]);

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

OnboardingBloc _bloc(
  IOnboardingRepository repository, {
  _TrackingLocalAuthSessionStore? store,
}) => OnboardingBloc(repository, store ?? _TrackingLocalAuthSessionStore());

Future<void> _settleBloc() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

UserEntity _user({
  OnboardingCheckpoint? next,
  String? name,
  String? email,
  String? birthCity,
  String? birthTimezone,
  double? birthLatitude,
  double? birthLongitude,
  BirthTimeKnowledge? birthTimeKnowledge,
  List<OnboardingInterest>? interests,
  OnboardingReadingVoice? readingVoice,
}) => UserEntity(
  id: 'user-1',
  isNewUser: false,
  hasCompletedOnboarding: false,
  language: 'vi',
  name: name,
  email: email,
  birthCity: birthCity,
  birthTimezone: birthTimezone,
  birthLatitude: birthLatitude,
  birthLongitude: birthLongitude,
  birthTimeKnowledge: birthTimeKnowledge,
  interests: interests,
  readingVoice: readingVoice,
  nextRequiredCheckpoint: next,
);

AuthSessionEntity _session() {
  final user = _user(
    name: 'Linh',
  ).copyWith(hasCompletedOnboarding: true, nextRequiredCheckpoint: null);
  return AuthSessionEntity(
    accessToken: 'access',
    refreshToken: 'refresh',
    user: user,
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'vi',
    entitlement: const EntitlementEntity(
      plan: PaymentPlan.free,
      preferredInterpretationStyle: OnboardingReadingVoice.digitalSoulmate,
      preferredInterpretationLength: OnboardingReadingLengthEnum.brief,
      ahaConsumed: false,
    ),
  );
}

final class _ScriptedOnboardingRepository implements IOnboardingRepository {
  _ScriptedOnboardingRepository({this.onSubmit});

  final Future<OnboardingSubmitResult> Function(
    OnboardingCheckpointSubmission submission,
  )?
  onSubmit;
  final submissions = <OnboardingCheckpointSubmission>[];

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) {
    submissions.add(submission);
    return onSubmit?.call(submission) ??
        Future<OnboardingSubmitResult>.error(StateError('Unexpected request'));
  }
}

final class _TrackingLocalAuthSessionStore extends LocalAuthSessionStore {
  _TrackingLocalAuthSessionStore({
    this.failUpdates = false,
    this.failSaves = false,
  }) : super(_NoopSecureStore());

  final bool failUpdates;
  final bool failSaves;
  final updatedUsers = <UserEntity>[];
  final savedSessions = <AuthSessionEntity>[];

  @override
  Future<void> updateCachedUser(UserEntity user) async {
    if (failUpdates) throw StateError('Secure storage unavailable');
    updatedUsers.add(user);
  }

  @override
  Future<void> save(AuthSessionEntity session) async {
    savedSessions.add(session);
    if (failSaves) throw StateError('Secure storage unavailable');
  }
}

final class _NoopSecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}
