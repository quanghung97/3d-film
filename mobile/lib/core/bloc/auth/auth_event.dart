part of 'auth_bloc.dart';

/// Events driving app-wide authentication state.
@freezed
sealed class AuthEvent with _$AuthEvent {
  /// Fired once on app start to resolve the cold-start landing screen.
  const factory AuthEvent.startupRequested() = AuthStartupRequested;

  /// Fired by `LoginBloc` after a successful sign-in.
  const factory AuthEvent.loginSucceeded(UserEntity user) = AuthLoginSucceeded;

  /// Applies a canonical intermediate onboarding snapshot without changing the
  /// route-facing onboarding-required state shape.
  const factory AuthEvent.onboardingSnapshotUpdated(UserEntity user) =
      AuthOnboardingSnapshotUpdated;

  /// Transitions to authenticated only after the final session was persisted.
  const factory AuthEvent.onboardingSessionSaved(AuthSessionEntity session) =
      AuthOnboardingSessionSaved;

  /// Fired on sign-out.
  const factory AuthEvent.loggedOut() = AuthLoggedOut;
}
