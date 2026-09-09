import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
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
}
