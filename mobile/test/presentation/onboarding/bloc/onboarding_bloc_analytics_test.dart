import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';

import '../../../core/analytics/fake_analytics_service.dart';

void main() {
  group('onboarding_step_complete (Sheet 1 #3)', () {
    test('an accepted profile checkpoint reports its step name', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics);
      addTearDown(bloc.close);

      await _submitProfile(bloc);

      expect(analytics.parametersOf(AnalyticsEvent.onboardingStepComplete), {
        'step_name': 'profile',
        'has_birth_time': 'false',
      });
    });

    test('a known birth time is reported as a string, never a bool', () async {
      final analytics = FakeAnalyticsService();
      // The snapshot the birth-time checkpoint returns is the first one that
      // carries an exact time, so that is the step whose event reports `true`.
      final bloc = OnboardingBloc(
        _ScriptedRepository(
          onSubmit: (_) async => OnboardingSubmitResult.intermediate(
            _user(next: OnboardingCheckpoint.preferences),
          ),
        ),
        analytics,
      );
      addTearDown(bloc.close);

      // Knowledge answered `known` but no hour/minute saved yet: the one
      // snapshot whose computed next step is the birth-time picker.
      bloc.add(
        OnboardingEvent.initialized(
          user: _user(
            next: OnboardingCheckpoint.birthTime,
          ).copyWith(birthHour: null, birthMinute: null),
        ),
      );
      await _settle();
      bloc
        ..add(
          const OnboardingEvent.birthTimeChanged(
            TimeOfDay(hour: 8, minute: 30),
          ),
        )
        ..add(const OnboardingEvent.continueRequested());
      await _settle();

      final parameters = analytics.parametersOf(
        AnalyticsEvent.onboardingStepComplete,
      );
      expect(parameters?['has_birth_time'], 'true');
      // The recording fake reproduces Firebase's String/num constraint, so a
      // bool here would have thrown rather than reached this assertion.
      expect(parameters?['has_birth_time'], isA<String>());
    });

    test('a rejected checkpoint reports nothing', () async {
      final analytics = FakeAnalyticsService();
      final bloc = OnboardingBloc(_FailingRepository(), analytics);
      addTearDown(bloc.close);

      await _submitProfile(bloc);

      expect(analytics.names, isEmpty);
    });
  });

  group('consent_accepted (Sheet 1 #5) and onboarding_complete (#4)', () {
    test(
      'the final session reports consent, completion and properties',
      () async {
        final analytics = FakeAnalyticsService();
        final bloc = OnboardingBloc(
          _ScriptedRepository(
            onSubmit: (_) async =>
                OnboardingSubmitResult.finalSession(_completedUser()),
          ),
          analytics,
        );
        addTearDown(bloc.close);

        bloc.add(
          OnboardingEvent.initialized(
            user: _user(next: OnboardingCheckpoint.consent),
          ),
        );
        await _settle();
        bloc.add(const OnboardingEvent.consentChanged(true));
        await _settle();
        bloc.add(const OnboardingEvent.continueRequested());
        await _settle();

        expect(analytics.tutorialMarkers, 1);
        expect(analytics.parametersOf(AnalyticsEvent.consentAccepted), {
          'consent_version': AppConstants.consentVersion,
        });
        expect(analytics.parametersOf(AnalyticsEvent.onboardingComplete), {
          'mode': 'life_map',
          'interest': 'spiritual',
        });
        expect(analytics.propertyOf(AnalyticsUserProperty.appMode), 'life_map');
        expect(
          analytics.propertyOf(AnalyticsUserProperty.hasBirthTime),
          'true',
        );
        expect(
          analytics.propertyOf(AnalyticsUserProperty.primaryInterest),
          'spiritual',
        );
        expect(
          analytics.propertyOf(AnalyticsUserProperty.consentVersion),
          AppConstants.consentVersion,
        );
        expect(
          analytics.propertyOf(AnalyticsUserProperty.interpretationStyle),
          'digital_soulmate',
        );
        expect(
          analytics.propertyOf(AnalyticsUserProperty.interpretationLength),
          'brief',
        );
      },
    );

    test('an intermediate result never reports completion', () async {
      final analytics = FakeAnalyticsService();
      final bloc = _bloc(analytics);
      addTearDown(bloc.close);

      await _submitProfile(bloc);

      expect(analytics.logged(AnalyticsEvent.onboardingComplete), isFalse);
      expect(analytics.logged(AnalyticsEvent.consentAccepted), isFalse);
      expect(analytics.tutorialMarkers, 0);
    });

    test('a user without a birth time completes in journal mode', () async {
      final analytics = FakeAnalyticsService();
      final completed = _completedUser().copyWith(
        birthTimeKnowledge: BirthTimeKnowledge.unknown,
        birthHour: null,
        birthMinute: null,
        accessMode: AccessMode.journal,
      );
      final bloc = OnboardingBloc(
        _ScriptedRepository(
          onSubmit: (_) async => OnboardingSubmitResult.finalSession(completed),
        ),
        analytics,
      );
      addTearDown(bloc.close);

      bloc.add(
        OnboardingEvent.initialized(
          user: _user(next: OnboardingCheckpoint.consent),
        ),
      );
      await _settle();
      bloc.add(const OnboardingEvent.consentChanged(true));
      await _settle();
      bloc.add(const OnboardingEvent.continueRequested());
      await _settle();

      expect(
        analytics.parametersOf(AnalyticsEvent.onboardingComplete)?['mode'],
        'journal',
      );
      expect(analytics.propertyOf(AnalyticsUserProperty.hasBirthTime), 'false');
    });
  });
}

OnboardingBloc _bloc(FakeAnalyticsService analytics) => OnboardingBloc(
  _ScriptedRepository(
    onSubmit: (_) async => OnboardingSubmitResult.intermediate(
      _user(next: OnboardingCheckpoint.birthDate, withBirthTime: false),
    ),
  ),
  analytics,
);

Future<void> _submitProfile(OnboardingBloc bloc) async {
  bloc.add(const OnboardingEvent.nameChanged('Linh'));
  await _settle();
  bloc.add(const OnboardingEvent.genderChanged(Gender.female));
  await _settle();
  bloc.add(const OnboardingEvent.continueRequested());
  await _settle();
}

Future<void> _settle() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

UserEntity _user({
  required OnboardingCheckpoint next,
  bool withBirthTime = true,
}) => UserEntity(
  id: 'user-1',
  isNewUser: false,
  hasCompletedOnboarding: false,
  language: 'vi',
  name: 'Linh',
  gender: Gender.female,
  profileSubmittedAt: DateTime.utc(2026, 9, 11),
  birthDate: DateTime.utc(1990),
  birthCity: 'Hanoi',
  birthTimezone: 'Asia/Ho_Chi_Minh',
  birthTimeKnowledge: withBirthTime
      ? BirthTimeKnowledge.known
      : BirthTimeKnowledge.unknown,
  birthHour: withBirthTime ? 8 : null,
  birthMinute: withBirthTime ? 30 : null,
  interests: const [InterpretationDomain.spiritual],
  readingVoice: ReadingVoiceEnum.digitalSoulmate,
  readingLength: ReadingDepthEnum.brief,
  nextRequiredCheckpoint: next,
);

UserEntity _completedUser() =>
    _user(next: OnboardingCheckpoint.consent).copyWith(
      hasCompletedOnboarding: true,
      consentAccepted: true,
      accessMode: AccessMode.lifeMap,
      nextRequiredCheckpoint: null,
    );

final class _ScriptedRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  _ScriptedRepository({required this.onSubmit});

  final Future<OnboardingSubmitResult> Function(
    OnboardingCheckpointSubmission submission,
  )
  onSubmit;

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => onSubmit(submission);
}

final class _FailingRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => Future.error(StateError('rejected'));
}
