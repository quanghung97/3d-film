part of 'auth_bloc.dart';

/// Events driving app-wide authentication state.
@freezed
sealed class AuthEvent with _$AuthEvent {
  /// Fired once on app start to resolve the cold-start landing screen.
  const factory AuthEvent.startupRequested() = AuthStartupRequested;

  /// Adopts a verified auth session after login before refreshing payment state.
  const factory AuthEvent.sessionAdopted(AuthSessionEntity session) =
      AuthSessionAdopted;

  /// Adopts a user after login or session restoration, then refreshes payment state.
  const factory AuthEvent.loginSucceeded(UserEntity user) = AuthLoginSucceeded;

  /// Refetches the payment state for an already authenticated account.
  const factory AuthEvent.entitlementRefreshRequested() =
      AuthEntitlementRefreshRequested;

  /// Applies a verified payment snapshot only for its original account/request.
  const factory AuthEvent.entitlementSnapshotReceived({
    required String userId,
    required int requestId,
    required PaymentStateSnapshotEntity snapshot,
  }) = AuthEntitlementSnapshotReceived;

  /// Applies a verified paywall result to the current authenticated session.
  const factory AuthEvent.entitlementSnapshotApplied(
    PaymentStateSnapshotEntity snapshot,
  ) = AuthEntitlementSnapshotApplied;

  /// Applies a canonical intermediate onboarding snapshot without changing the
  /// route-facing onboarding-required state shape.
  const factory AuthEvent.onboardingSnapshotUpdated(UserEntity user) =
      AuthOnboardingSnapshotUpdated;

  /// Transitions to authenticated only after the final session was persisted.
  const factory AuthEvent.onboardingSessionSaved(AuthSessionEntity session) =
      AuthOnboardingSessionSaved;

  /// Fired on sign-out.
  const factory AuthEvent.loggedOut() = AuthLoggedOut;

  /// Fired on account deletion.
  const factory AuthEvent.deleteAccount() = AuthDeleteAccount;
}
