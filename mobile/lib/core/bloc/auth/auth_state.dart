part of 'auth_bloc.dart';

/// App-wide authentication state consumed by the GoRouter redirect.
@freezed
sealed class AuthState with _$AuthState {
  /// Before startup resolves — the router shows the splash screen.
  const factory AuthState.initial() = AuthInitial;

  /// Startup is in flight — the router holds on the splash screen.
  const factory AuthState.loading() = AuthLoading;

  /// A valid session exists with the latest server-authoritative payment state.
  const factory AuthState.authenticated(
    UserEntity user, {
    PaymentStateSnapshotEntity? paymentState,
    ApiException? entitlementRefreshError,

    /// True while a payment-state refresh is in flight for this session.
    @Default(false) bool isRefreshingEntitlement,
  }) = AuthAuthenticated;

  /// Authentication succeeded but the user must complete onboarding first.
  const factory AuthState.onboardingRequired(
    UserEntity user, {
    PaymentStateSnapshotEntity? paymentState,
    ApiException? entitlementRefreshError,

    /// True while a payment-state refresh is in flight for this session.
    @Default(false) bool isRefreshingEntitlement,
    /// True only when this onboarding state came from startup restoration.
    @Default(false) bool isColdStartSession,
  }) = AuthOnboardingRequired;

  /// No valid session
  const factory AuthState.unauthenticated() = AuthUnauthenticated;
}

extension AuthStateX on AuthState {
  bool get isAuthenticated => this is AuthAuthenticated;
  bool get isUnauthenticated => this is AuthUnauthenticated;

  UserEntity? get user => this is AuthAuthenticated
      ? (this as AuthAuthenticated).user
      : this is AuthOnboardingRequired
      ? (this as AuthOnboardingRequired).user
      : null;

  PaymentStateSnapshotEntity? get paymentState => this is AuthAuthenticated
      ? (this as AuthAuthenticated).paymentState
      : this is AuthOnboardingRequired
      ? (this as AuthOnboardingRequired).paymentState
      : null;

  /// True while the payment-state refresh for this session is still in flight.
  ///
  /// Ask surfaces keep their send action disabled until this clears, so a user
  /// cannot submit against a quota that has not been resolved yet.
  bool get isRefreshingEntitlement => switch (this) {
    AuthAuthenticated(:final isRefreshingEntitlement) ||
    AuthOnboardingRequired(:final isRefreshingEntitlement) =>
      isRefreshingEntitlement,
    _ => false,
  };

  ApiException? get entitlementRefreshError => this is AuthAuthenticated
      ? (this as AuthAuthenticated).entitlementRefreshError
      : this is AuthOnboardingRequired
      ? (this as AuthOnboardingRequired).entitlementRefreshError
      : null;
}
