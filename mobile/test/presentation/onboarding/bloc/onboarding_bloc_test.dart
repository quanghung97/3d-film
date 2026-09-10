import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';

void main() {
  test('saves profile data in the onboarding state', () async {
    final bloc = OnboardingBloc();

    bloc.add(const OnboardingEvent.nameChanged('Linh'));
    bloc.add(const OnboardingEvent.genderChanged(Gender.female));
    bloc.add(
      const OnboardingEvent.orientationChanged(SexualOrientation.straight),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.name, 'Linh');
    expect(bloc.state.gender, Gender.female);
    expect(bloc.state.sexualOrientation, SexualOrientation.straight);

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

  test('saves birth time knowledge in the onboarding state', () async {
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

  test('derives the period when saving an exact birth time', () async {
    final bloc = OnboardingBloc();

    bloc.add(
      const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 16, minute: 41)),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.birthTime, const TimeOfDay(hour: 16, minute: 41));
    expect(bloc.state.birthTimePeriod, AppTimePickerPeriod.pm);
    expect(bloc.state.birthTimeKnowledge, BirthTimeKnowledge.known);

    await bloc.close();
  });

  test('converts a birth time when changing its period', () async {
    final bloc = OnboardingBloc();

    bloc.add(
      const OnboardingEvent.birthTimeChanged(TimeOfDay(hour: 0, minute: 41)),
    );
    await Future<void>.delayed(Duration.zero);
    bloc.add(
      const OnboardingEvent.birthTimePeriodChanged(AppTimePickerPeriod.pm),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.birthTime, const TimeOfDay(hour: 12, minute: 41));
    expect(bloc.state.birthTimePeriod, AppTimePickerPeriod.pm);
    expect(bloc.state.birthTimeKnowledge, BirthTimeKnowledge.known);

    await bloc.close();
  });

  test('toggles multiple interests in the onboarding state', () async {
    final bloc = OnboardingBloc();

    expect(bloc.state.interests, [
      OnboardingInterest.spirituality,
      OnboardingInterest.fengShuiLifestyle,
    ]);

    bloc.add(const OnboardingEvent.interestToggled(OnboardingInterest.health));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.interests, contains(OnboardingInterest.health));

    bloc.add(
      const OnboardingEvent.interestToggled(OnboardingInterest.spirituality),
    );
    await Future<void>.delayed(Duration.zero);
    expect(
      bloc.state.interests,
      isNot(contains(OnboardingInterest.spirituality)),
    );

    await bloc.close();
  });
}
