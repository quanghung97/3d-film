part of 'onboarding_bloc.dart';

@freezed
sealed class OnboardingEvent with _$OnboardingEvent {
  /// Fired as the `PageView` scrolls, carrying the newly settled page index.
  const factory OnboardingEvent.pageChanged(int index) = OnboardingPageChanged;
}
