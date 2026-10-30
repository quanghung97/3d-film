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

    /// Successful current-session account language confirmation, independent
    /// of cached user.language equality; zero means not yet acknowledged.
    @Default(0) int languageAcknowledgementRevision,

    /// The canonical active choice confirmed by that acknowledgement.
    AppLanguageChoice? acknowledgedLanguage,
    PaymentStateSnapshotEntity? paymentState,
    AppFailure? entitlementRefreshError,

    /// True while a payment-state refresh is in flight for this session.
    @Default(false) bool isRefreshingEntitlement,
    @Default(AppBlocStatus.initial) AppBlocStatus logoutStatus,
    @Default(null) AppFailure? logoutError,

    @Default(AppBlocStatus.initial) AppBlocStatus deleteAccountStatus,
    @Default(null) AppFailure? deleteAccountError,
  }) = AuthAuthenticated;

  /// Authentication succeeded but the user must complete onboarding first.
  const factory AuthState.onboardingRequired(
    UserEntity user, {

    /// Successful current-session account language confirmation, independent
    /// of cached user.language equality; zero means not yet acknowledged.
    @Default(0) int languageAcknowledgementRevision,

    /// The canonical active choice confirmed by that acknowledgement.
    AppLanguageChoice? acknowledgedLanguage,
    PaymentStateSnapshotEntity? paymentState,
    AppFailure? entitlementRefreshError,

    /// True while a payment-state refresh is in flight for this session.
    @Default(false) bool isRefreshingEntitlement,

    /// True only when this onboarding state came from startup restoration.
    @Default(false) bool isColdStartSession,
  }) = AuthOnboardingRequired;

  /// No valid session
  const factory AuthState.unauthenticated({String? reason}) =
      AuthUnauthenticated;
}

extension AuthStateX on AuthState {
  int get languageAcknowledgementRevision => switch (this) {
    AuthAuthenticated(:final languageAcknowledgementRevision) ||
    AuthOnboardingRequired(
      :final languageAcknowledgementRevision,
    ) => languageAcknowledgementRevision,
    _ => 0,
  };
  AppLanguageChoice? get acknowledgedLanguage => switch (this) {
    AuthAuthenticated(:final acknowledgedLanguage) ||
    AuthOnboardingRequired(:final acknowledgedLanguage) => acknowledgedLanguage,
    _ => null,
  };
  bool get isAuthenticated => this is AuthAuthenticated;
  bool get isUnauthenticated => this is AuthUnauthenticated;

  UserEntity? get user => this is AuthAuthenticated
      ? (this as AuthAuthenticated).user
      : this is AuthOnboardingRequired
      ? (this as AuthOnboardingRequired).user
      : null;

  AppBlocStatus get logoutStatus => this is AuthAuthenticated
      ? (this as AuthAuthenticated).logoutStatus
      : AppBlocStatus.initial;

  AppFailure? get logoutError => this is AuthAuthenticated
      ? (this as AuthAuthenticated).logoutError
      : null;

  AppBlocStatus get deleteAccountStatus => this is AuthAuthenticated
      ? (this as AuthAuthenticated).deleteAccountStatus
      : AppBlocStatus.initial;

  AppFailure? get deleteAccountError => this is AuthAuthenticated
      ? (this as AuthAuthenticated).deleteAccountError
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
    AuthOnboardingRequired(
      :final isRefreshingEntitlement,
    ) => isRefreshingEntitlement,
    _ => false,
  };

  AppFailure? get entitlementRefreshError => this is AuthAuthenticated
      ? (this as AuthAuthenticated).entitlementRefreshError
      : this is AuthOnboardingRequired
      ? (this as AuthOnboardingRequired).entitlementRefreshError
      : null;
}

extension AuthAuthenticatedX on AuthAuthenticated {
  AuthAuthenticated copyWith({
    UserEntity? user,
    int? languageAcknowledgementRevision,
    AppLanguageChoice? acknowledgedLanguage,
    PaymentStateSnapshotEntity? paymentState,
    AppFailure? entitlementRefreshError,
    bool? isRefreshingEntitlement,
    AppBlocStatus? logoutStatus,
    AppFailure? logoutError,
    AppBlocStatus? deleteAccountStatus,
    AppFailure? deleteAccountError,
  }) {
    return AuthAuthenticated(
      user ?? this.user,
      languageAcknowledgementRevision:
          languageAcknowledgementRevision ??
          this.languageAcknowledgementRevision,
      acknowledgedLanguage: acknowledgedLanguage ?? this.acknowledgedLanguage,
      paymentState: paymentState ?? this.paymentState,
      entitlementRefreshError:
          entitlementRefreshError ?? this.entitlementRefreshError,
      isRefreshingEntitlement:
          isRefreshingEntitlement ?? this.isRefreshingEntitlement,
      logoutStatus: logoutStatus ?? this.logoutStatus,
      logoutError: logoutError ?? this.logoutError,
      deleteAccountStatus: deleteAccountStatus ?? this.deleteAccountStatus,
      deleteAccountError: deleteAccountError ?? this.deleteAccountError,
    );
  }
}
