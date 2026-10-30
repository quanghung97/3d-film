part of 'auth_bloc.dart';

/// Events driving app-wide authentication state.
@freezed
sealed class AuthEvent with _$AuthEvent {
  /// Fired once on app start to resolve the cold-start landing screen.
  const factory AuthEvent.startupRequested() = AuthStartupRequested;

  /// Adopts a user after login or session restoration, then refreshes payment state.
  const factory AuthEvent.loginSucceeded(UserEntity user) = AuthLoginSucceeded;

  /// Updates the authenticated user's local data (e.g. profile/preferences
  /// edits) without re-running login or entitlement side effects.
  const factory AuthEvent.userUpdated({UserEntity? user}) = AuthUserUpdated;

  /// Refreshes the device timezone after startup or a foreground transition.
  const factory AuthEvent.timezoneRefreshRequested() =
      AuthTimezoneRefreshRequested;

  /// Reconciles the effective local preference with the current account.
  const factory AuthEvent.languageSyncRequested(AppLanguageChoice language) =
      AuthLanguageSyncRequested;

  /// Revalidates the current effective choice on a later lifecycle trigger.
  const factory AuthEvent.languageRefreshRequested() =
      AuthLanguageRefreshRequested;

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
  const factory AuthEvent.onboardingSessionSaved(UserEntity user) =
      AuthOnboardingSessionSaved;

  /// Fired on sign-out.
  ///
  /// [reason] is what the resulting unauthenticated state reports to the user,
  /// defaulting to the "signed out successfully" confirmation. An automatic
  /// sign-out the user did not ask for must pass a silent reason instead.
  const factory AuthEvent.loggedOut({
    @Default(AppErrorCodeConstants.logoutReason) String reason,
  }) = AuthLoggedOut;

  /// Fired when the backend rejected the session itself.
  ///
  /// [code] is the backend business code that invalidated it (null when the
  /// 401 carried no envelope), so the user is told their session ended rather
  /// than that they signed out successfully.
  const factory AuthEvent.sessionExpired(String? code) = AuthSessionExpired;

  /// Fired on account deletion.
  const factory AuthEvent.deleteAccount() = AuthDeleteAccount;
}
