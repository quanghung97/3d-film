import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_length_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

void main() {
  test('saves profile data in the onboarding state', () async {
    final bloc = OnboardingBloc();

    bloc.add(const OnboardingEvent.nameChanged('Linh'));
    bloc.add(const OnboardingEvent.genderChanged(Gender.female));
    bloc.add(
      const OnboardingEvent.orientationChanged(SexualOrientation.homosexuality),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.name, 'Linh');
    expect(bloc.state.gender, Gender.female);
    expect(bloc.state.sexualOrientation, SexualOrientation.homosexuality);

    await bloc.close();
  });

  test('marks profile defaults initialized exactly once', () async {
    final bloc = OnboardingBloc();

    bloc.add(const OnboardingEvent.profileDefaultsInitialized());
    await Future<void>.delayed(Duration.zero);
    final initializedState = bloc.state;

    bloc.add(const OnboardingEvent.profileDefaultsInitialized());
    await Future<void>.delayed(Duration.zero);

    expect(initializedState.profileDefaultsInitialized, isTrue);
    expect(bloc.state, initializedState);

    await bloc.close();
  });

  test('saves the birth date in the onboarding state', () async {
    final bloc = OnboardingBloc();
    final birthDate = DateTime(1996, 7, 17);

    bloc.add(OnboardingEvent.birthDateChanged(birthDate));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.birthDate, birthDate);

    await bloc.close();
  });

  test('saves the selected birth place in the onboarding state', () async {
    final bloc = OnboardingBloc();
    const birthPlace = BirthPlaceEntity(
      placeId: 123,
      displayName: 'Ho Chi Minh, Vietnam',
      latitude: 10.8231,
      longitude: 106.6297,
      city: 'Ho Chi Minh City',
      country: 'Vietnam',
    );

    bloc.add(const OnboardingEvent.birthPlaceChanged(birthPlace));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.birthPlace, birthPlace);

    await bloc.close();
  });

  test('marks birth time as unknown', () async {
    final bloc = OnboardingBloc();

    bloc.add(
      const OnboardingEvent.birthTimeKnowledgeChanged(
        BirthTimeKnowledge.unknown,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.birthTimeKnowledge, BirthTimeKnowledge.unknown);

    await bloc.close();
  });

  test(
    'stores canonical birth time and period when a time is selected',
    () async {
      final bloc = OnboardingBloc();

      bloc.add(
        const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 18, minute: 30)),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.birthTime, const TimeOfDay(hour: 18, minute: 30));
      expect(bloc.state.birthTimePeriod, AppTimePickerPeriod.pm);
      expect(bloc.state.birthTimeKnowledge, BirthTimeKnowledge.known);

      await bloc.close();
    },
  );

  test(
    'changes an existing birth time period without losing minutes',
    () async {
      final bloc = OnboardingBloc();
      bloc.add(
        const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 9, minute: 42)),
      );
      await Future<void>.delayed(Duration.zero);

      bloc.add(
        const OnboardingEvent.birthTimePeriodChanged(AppTimePickerPeriod.pm),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.birthTime, const TimeOfDay(hour: 21, minute: 42));
      expect(bloc.state.birthTimePeriod, AppTimePickerPeriod.pm);

      await bloc.close();
    },
  );

  test('toggles onboarding interests in order', () async {
    final bloc = OnboardingBloc();

    bloc.add(const OnboardingEvent.interestToggled(OnboardingInterest.career));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.interests, contains(OnboardingInterest.career));

    bloc.add(const OnboardingEvent.interestToggled(OnboardingInterest.career));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.interests, isNot(contains(OnboardingInterest.career)));

    await bloc.close();
  });

  test('saves the selected reading voice', () async {
    final bloc = OnboardingBloc();

    bloc.add(
      const OnboardingEvent.readingVoiceChanged(
        OnboardingReadingVoice.practicalCoach,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.readingVoice, OnboardingReadingVoice.practicalCoach);

    await bloc.close();
  });

  test(
    'keeps brief by default and updates the transient reading length',
    () async {
      final bloc = OnboardingBloc();

      expect(bloc.state.readingLength, OnboardingReadingLengthEnum.brief);

      bloc.add(
        const OnboardingEvent.readingLengthChanged(
          OnboardingReadingLengthEnum.balanced,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.readingLength, OnboardingReadingLengthEnum.balanced);

      await bloc.close();
    },
  );

  test(
    'allows continuing from the reading voice page with its default voice',
    () async {
      const state = OnboardingState(currentPage: 6);

      expect(state.canContinue, isTrue);
    },
  );
}
