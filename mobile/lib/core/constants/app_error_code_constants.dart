import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/i18n/l10n.dart';

/// Backend business error codes returned by the LifeLight API.
///
/// Runtime error envelope:
///
/// ```json
/// {
///   "error": "<localized message>",
///   "code": "AUTH-001"
/// }
/// ```
///
/// These codes are independent from HTTP status codes. Some business codes
/// intentionally appear with more than one HTTP status, therefore callers
/// should combine [code] with the HTTP status when the distinction matters.
///
/// HTTP status values belong in `AppStatusCodeConstants`.
abstract final class AppErrorCodeConstants {
  // ---------------------------------------------------------------------------
  // Authentication / session / access control
  // ---------------------------------------------------------------------------

  /// Journal session is no longer valid.
  ///
  /// Runtime examples:
  /// - user no longer exists
  /// - user was deleted
  /// - journal unlock session expired
  ///
  /// Typical HTTP status: 401.
  static const String invalidSession = 'AUTH-001';

  /// The email/provider identity is already associated with another
  /// account or another sign-in method.
  ///
  /// Typical HTTP status: 409.
  static const String identityConflict = 'AUTH-002';

  /// Access is blocked by the current account/onboarding/entitlement state.
  ///
  /// Runtime examples:
  /// - onboarding already completed
  /// - Life Map unavailable for the current mode/tier
  /// - synastry content locked after entitlement loss
  ///
  /// HTTP status: 401 or 403.
  static const String accessRestricted = 'AUTH-003';

  /// Generic authorization denial that is unrelated to onboarding state.
  ///
  /// Typical HTTP status: 403.
  ///
  /// NOTE: this moved from AUTH-009 to AUTH-014 when permanent account
  /// deletion repurposed AUTH-009 for "session revoked". A generic permission
  /// error must not tell a signed-in user their session ended and bounce them
  /// to the login screen.
  static const String accessDenied = 'AUTH-014';

  /// The session was revoked, or the account is being permanently deleted.
  ///
  /// Typical HTTP status: 401. Terminal: clear the local session and route to
  /// sign-in. Never offer a retry — the credential is dead, not transient.
  static const String sessionRevoked = 'AUTH-009';

  /// A refresh token was replayed after rotation, so its whole family was
  /// revoked as an attack signal.
  ///
  /// Typical HTTP status: 401. Terminal, same handling as [sessionRevoked].
  static const String refreshTokenReuse = 'AUTH-010';

  /// Sign-in used an identity whose account is still being deleted.
  ///
  /// Typical HTTP status: 409. NOT a fixable sign-in failure — the user must
  /// wait for the purge to finish, after which the identity can create a
  /// brand-new account.
  static const String accountDeletionInProgress = 'AUTH-011';

  /// The quota identity being linked already belongs to another active
  /// account.
  ///
  /// Typical HTTP status: 409. Surfaces as a link failure; the current session
  /// is unaffected.
  static const String quotaIdentityConflict = 'AUTH-012';

  /// Journal is temporarily locked after too many incorrect PIN attempts.
  ///
  /// Typical HTTP status: 423.
  static const String journalTemporarilyLocked = 'AUTH-004';

  /// The journal needs its PIN re-entered — the sliding unlock window lapsed
  /// after 15 idle minutes.
  ///
  /// Deliberately distinct from [invalidSession]: the session is still valid,
  /// so this must NOT reach [requiresForceLogout]. Sending the user back to
  /// the PIN screen is the whole response; signing them out of the app would
  /// be a gross overreaction to an idle journal tab.
  ///
  /// Typical HTTP status: 401.
  static const String journalUnlockRequired = 'AUTH-013';

  /// Social/OAuth provider token or provider identity is invalid.
  ///
  /// Typical HTTP status: 401.
  static const String invalidSocialCredential = 'AUTH-005';

  /// Refresh token or refresh session is invalid.
  ///
  /// Runtime examples:
  /// - refresh token expired
  /// - refresh token invalid
  /// - user no longer exists
  /// - user soft-deleted
  /// - account recovery window expired
  ///
  /// Typical HTTP status: 401.
  static const String invalidRefreshToken = 'AUTH-006';

  /// The provider account is already linked to another user.
  ///
  /// Typical HTTP status: 409.
  static const String providerAlreadyLinked = 'AUTH-007';

  /// The provider cannot be unlinked because it is the account's last
  /// available sign-in method.
  ///
  /// Typical HTTP status: 409.
  static const String lastSignInMethod = 'AUTH-008';

  // ---------------------------------------------------------------------------
  // Payment / subscription
  // ---------------------------------------------------------------------------

  /// Store proof is invalid, unverifiable, or outside the approved two-SKU scope.
  ///
  /// HTTP status: 400 for a rejected claim or 503 when verification is retryable.
  static const String storeClaimInvalid = 'PAY-001';

  /// A verified Store lineage remains actively owned by another account.
  ///
  /// Typical HTTP status: 409.
  static const String storeClaimOwnedByAnotherAccount = 'PAY-002';

  /// Store reports a pending or otherwise non-terminal purchase.
  ///
  /// Typical HTTP status: 409.
  static const String storeClaimPending = 'PAY-003';

  /// Legacy generic unsupported-payment code retained for older callers.
  static const String unsupportedPayment = 'PAY-001';

  /// Legacy receipt-validation code retained for older callers.
  static const String invalidReceipt = 'PAY-002';

  /// Legacy expired-receipt code retained for older callers.
  static const String expiredReceipt = 'PAY-003';

  /// Product reference from the client does not match the verified receipt.
  ///
  /// Typical HTTP status: 400.
  static const String productMismatch = 'PAY-004';

  /// No subscription plan exists for the provided product reference.
  ///
  /// Typical HTTP status: 404.
  static const String planNotFound = 'PAY-005';

  /// Payment verification request limit reached.
  ///
  /// Catalog-only at the time this mapping was created. No confirmed runtime
  /// throw path currently exists.
  static const String paymentVerificationLimit = 'PAY-006';

  /// Payment gateway or upstream provider is temporarily unavailable.
  ///
  /// Typical HTTP status: 502.
  static const String paymentGatewayUnavailable = 'PAY-007';

  /// Payment webhook/payload failed authentication or signature verification.
  ///
  /// HTTP status: 400 or 401.
  static const String invalidPaymentSignature = 'PAY-008';

  /// Provider event arrived before the local subscription row exists.
  ///
  /// The provider is expected to retry later.
  ///
  /// Typical HTTP status: 503.
  static const String subscriptionNotReady = 'PAY-009';

  /// Entitlement ticket could not be generated or signed.
  ///
  /// Typical HTTP status: 500.
  static const String entitlementTicketFailed = 'PAY-010';

  /// The subscription is already owned by another account.
  ///
  /// Typical HTTP status: 409.
  static const String subscriptionOwnedByAnotherAccount = 'PAY-011';

  // ---------------------------------------------------------------------------
  // Premium / quota / practice
  // ---------------------------------------------------------------------------

  /// Daily affirmation regeneration quota has been exhausted.
  ///
  /// Typical HTTP status: 429.
  static const String affirmationRegenerationLimit = 'PRAC-002';

  /// The requested feature requires an active Premium entitlement.
  ///
  /// Typical HTTP status: 403.
  ///
  /// NOTE: This code intentionally does not follow the `DOMAIN-NNN` format.
  static const String premiumRequired = 'PREMIUM_REQUIRED';

  /// Generic quota or rate limit has been exceeded.
  ///
  /// Runtime examples:
  /// - Ask quota
  /// - rectification quota
  /// - synastry quota
  /// - request throttling
  ///
  /// HTTP status: 402 or 429.
  static const String quotaExceeded = 'QUOTA-001';

  /// Story quota has been exhausted.
  ///
  /// Typical HTTP status: 429.
  static const String storyQuotaExceeded = 'QUOTA-002';

  // ---------------------------------------------------------------------------
  // Resource / state
  // ---------------------------------------------------------------------------

  /// The requested resource does not exist or does not belong to the current
  /// user.
  ///
  /// Typical HTTP status: 404.
  static const String resourceNotFound = 'RES-001';

  /// The resource exists but is not in a state that allows the requested
  /// operation.
  ///
  /// Typical HTTP status: 409.
  static const String invalidResourceState = 'RES-002';

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  /// Generic request or domain validation failure.
  ///
  /// Runtime examples:
  /// - malformed request
  /// - missing PIN
  /// - PIN mismatch
  /// - wrong PIN
  /// - journal backdate attempt
  /// - invalid onboarding input
  /// - invalid rectification input
  ///
  /// HTTP status: 400 or 401.
  static const String validationFailed = 'VAL-001';

  /// User selected more than the allowed number of goals.
  ///
  /// Catalog-only at the time this mapping was created.
  static const String tooManyGoals = 'VAL-002';

  /// Goal content exceeds the configured character limit.
  ///
  /// Catalog-only at the time this mapping was created.
  ///
  /// NOTE: Backend translations currently disagree about the limit.
  static const String goalTooLong = 'VAL-003';

  /// Content does not satisfy the minimum length requirement.
  ///
  /// Catalog-only at the time this mapping was created.
  static const String contentTooShort = 'VAL-004';

  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------

  /// Object upload or presigned URL generation failed.
  ///
  /// Typical HTTP status: 500.
  static const String storageFailure = 'VB-005';

  // ---------------------------------------------------------------------------
  // AI
  // ---------------------------------------------------------------------------

  /// Vedic/LLM engine is unavailable or content generation failed.
  ///
  /// HTTP status: 500 or 503.
  static const String aiUnavailable = 'AI-001';

  // ---------------------------------------------------------------------------
  // Background jobs
  // ---------------------------------------------------------------------------

  /// Background job could not be dispatched.
  ///
  /// Typical HTTP status: 500.
  static const String jobDispatchFailed = 'JOB-001';

  // ---------------------------------------------------------------------------
  // Server
  // ---------------------------------------------------------------------------

  /// Generic server-side error or fallback error.
  ///
  /// Typical HTTP status: 500.
  ///
  /// NOTE:
  /// The backend currently also maps built-in HttpExceptions such as an
  /// invalid JWT from JwtAuthGuard to this code. Do not interpret this code
  /// alone as a reliable authentication failure.
  static const String internalServerError = 'SRV-001';

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Returns whether [code] belongs to the authentication domain.
  static bool isAuth(String? code) => code != null && code.startsWith('AUTH-');

  /// Returns whether [code] belongs to the payment domain.
  static bool isPayment(String? code) =>
      code != null && code.startsWith('PAY-');

  /// Returns whether [code] is a quota-related error.
  static bool isQuota(String? code) =>
      code == quotaExceeded ||
      code == storyQuotaExceeded ||
      code == affirmationRegenerationLimit;

  /// Returns whether [code] is related to validation.
  static bool isValidation(String? code) =>
      code != null && code.startsWith('VAL-');

  /// Returns whether [code] indicates that the refresh session is no longer
  /// usable.
  static bool isInvalidRefreshToken(String? code) =>
      code == invalidRefreshToken;

  /// Returns whether a 401 carrying [code] means the session itself is dead and
  /// the user must be signed out.
  ///
  /// A null [code] is treated as session-invalidating because a bare 401 with
  /// no envelope carries no evidence that the session is still usable.
  ///
  /// Deliberately excluded even though they can arrive with a 401:
  /// - [accessRestricted] (`AUTH-003`) reports an onboarding/entitlement
  ///   restriction, not a dead session.
  /// - [journalUnlockRequired] (`AUTH-013`) only requires the journal PIN.
  /// - [internalServerError] (`SRV-001`) is the backend's fallback code and is
  ///   documented as an unreliable authentication signal.
  ///
  /// Signing the user out for these would evict a perfectly valid session.
  static bool requiresForceLogout(String? code) =>
      code == null ||
      code == invalidSession ||
      code == invalidRefreshToken ||
      code == sessionRevoked ||
      code == refreshTokenReuse;

  /// Returns whether [code] indicates that Premium access is required.
  static bool isPremiumRequired(String? code) => code == premiumRequired;

  /// Returns whether [code] is a generic backend/server failure.
  static bool isServerFailure(String? code) =>
      code == internalServerError ||
      code == aiUnavailable ||
      code == jobDispatchFailed ||
      code == storageFailure;

  static const String deleteAccountReason = 'DELETE-001';
  static const String logoutReason = 'LOGOUT-001';

  /// The session died without the backend naming a code (a bare 401).
  ///
  /// Client-side only, like [logoutReason]: it exists so a forced sign-out
  /// still reports an expired session rather than falling back to the
  /// user-initiated "signed out successfully" confirmation.
  static const String sessionExpiredReason = 'SESSION-001';

  /// The app reset an unfinished onboarding session on cold start.
  ///
  /// Client-side only and deliberately absent from [displayMessage]'s switch:
  /// the user did not ask to sign out, so nothing is announced.
  static const String onboardingResetReason = 'ONBOARDING-001';
}

extension AppErrorCodeConstantsHelpers on String {
  /// The toast copy for an unauthenticated state carrying this reason, or an
  /// empty string when the sign-out should pass silently.
  ///
  /// Only a sign-out the user actually asked for may confirm success; every
  /// other teardown keeps the backend's own meaning.
  String get displayMessage {
    switch (this) {
      case AppErrorCodeConstants.deleteAccountReason:
        return l10n.deleteAccountSuccess;
      case AppErrorCodeConstants.logoutReason:
        return l10n.logoutSuccess;

      case AppErrorCodeConstants.invalidSession:
        return l10n.apiErrorAuthAccountUnavailable;
      case AppErrorCodeConstants.invalidRefreshToken:
      case AppErrorCodeConstants.sessionExpiredReason:
        return l10n.apiErrorAuthSessionExpired;
      case AppErrorCodeConstants.sessionRevoked:
      case AppErrorCodeConstants.refreshTokenReuse:
        return l10n.apiErrorAuthSessionRevoked;

      default:
        return '';
    }
  }

  /// The toast styling for this reason: only a user-initiated sign-out or a
  /// completed account deletion is a success, everything else is a failure.
  AppToastType get displayToastType =>
      this == AppErrorCodeConstants.logoutReason ||
          this == AppErrorCodeConstants.deleteAccountReason
      ? AppToastType.success
      : AppToastType.error;
}
