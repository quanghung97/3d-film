part of 'auth_bloc.dart';

/// Events driving app-wide authentication state.
@freezed
sealed class AuthEvent with _$AuthEvent {
  /// Fired once on app start to resolve the cold-start landing screen.
  const factory AuthEvent.startupRequested() = AuthStartupRequested;

  /// Fired by `LoginBloc` after a successful sign-in.
  const factory AuthEvent.loginSucceeded(UserEntity user) = AuthLoginSucceeded;

  /// Fired when the onboarding carousel is skipped or finished, so a later
  /// cold start goes straight to Welcome/Login instead of Onboarding again.
  const factory AuthEvent.onboardingSeen() = AuthOnboardingSeen;

  /// Fired on sign-out.
  const factory AuthEvent.loggedOut() = AuthLoggedOut;
}
