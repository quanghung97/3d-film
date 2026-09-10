import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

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
}
