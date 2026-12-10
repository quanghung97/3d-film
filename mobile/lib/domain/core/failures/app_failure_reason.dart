/// The specific business reason a repository call failed.
///
/// This is the typed replacement for the raw backend `code` string plus the
/// `meta['reason']` discriminator that used to travel into BLoC state. Every
/// value is a closed business concept the app reacts to or writes copy for, so
/// upper layers switch on this enum instead of comparing string literals.
///
/// Parsing a wire code into one of these values happens exactly once, at the
/// data boundary (`toAppFailure`). An unrecognised code becomes
/// [AppFailureReason.unknown] rather than leaking the literal onward.
enum AppFailureReason {
  // ---------------------------------------------------------------------------
  // Transport — no backend verdict at all
  // ---------------------------------------------------------------------------

  /// The device could not reach the backend (offline, DNS, TLS, socket drop).
  network,

  /// The request was sent but no response arrived inside the client timeout.
  timeout,

  /// The caller cancelled the request; nothing failed and nothing is shown.
  cancelled,

  // ---------------------------------------------------------------------------
  // Session / authentication — the credential itself
  // ---------------------------------------------------------------------------

  /// `AUTH-001` — the session is no longer valid (user gone or deleted).
  invalidSession,

  /// `AUTH-006` — the refresh token or refresh session is unusable.
  expiredSession,

  /// `AUTH-009`/`AUTH-010` — the session was revoked, or a rotated refresh
  /// token was replayed and its whole family was invalidated.
  revokedSession,

  /// `AUTH-005` — the social/OAuth credential the client presented is invalid.
  invalidSocialCredential,

  /// The session died without the backend naming a code (a bare 401).
  unnamedSessionEnd,

  // ---------------------------------------------------------------------------
  // Access control — the credential is fine, the action is not allowed
  // ---------------------------------------------------------------------------

  /// `AUTH-003` — blocked by account/onboarding/entitlement state.
  accessRestricted,

  /// `AUTH-014` — a generic authorization denial unrelated to onboarding.
  accessDenied,

  /// `PREMIUM_REQUIRED` — the feature needs an active Premium entitlement.
  premiumRequired,

  // ---------------------------------------------------------------------------
  // Conflict — server state disagrees with the request
  // ---------------------------------------------------------------------------

  /// `AUTH-002` — the identity already belongs to another account or method.
  identityConflict,

  /// `AUTH-011` — the identity's account is still being purged.
  accountDeletionInProgress,

  /// `AUTH-015` — pending deletion can be cancelled only with explicit consent.
  accountReactivationRequired,

  /// `AUTH-012` — the quota identity belongs to another active account.
  quotaIdentityConflict,

  /// `AUTH-007` — the provider account is already linked elsewhere.
  providerAlreadyLinked,

  /// `AUTH-008` — the provider is the account's last sign-in method.
  lastSignInMethod,

  /// `RES-002` — the resource exists but its state forbids this operation.
  invalidResourceState,

  // ---------------------------------------------------------------------------
  // Journal PIN gate
  // ---------------------------------------------------------------------------

  /// `AUTH-004` — locked out after too many wrong PIN attempts.
  journalLockedOut,

  /// `AUTH-013` — the sliding unlock window lapsed; re-enter the PIN.
  journalUnlockRequired,

  /// `VAL-001` + `journal_pin_required` — no PIN has ever been set.
  journalPinRequired,

  /// `VAL-001` + `wrong_pin` — the unlock PIN was wrong.
  journalWrongPin,

  /// `VAL-001` + `wrong_current_pin` — the current PIN in a change was wrong.
  journalWrongCurrentPin,

  /// Client-side: the confirmation PIN did not match the first entry.
  journalPinMismatch,

  /// `VAL-001` + `journal_pin_already_set` — a PIN appeared since the probe.
  journalPinAlreadySet,

  /// `AUTH-003` + `reauth_required` — `resetPin` needs a fresh IdP re-auth.
  journalReauthRequired,

  /// Re-auth succeeded but against a different account than the signed-in one.
  journalAccountMismatch,

  // ---------------------------------------------------------------------------
  // Payment / subscription
  // ---------------------------------------------------------------------------

  /// `PAY-001` — the Store proof is invalid or out of the approved SKU scope.
  storeClaimInvalid,

  /// `PAY-001` arriving as a retryable upstream verification outage.
  storeVerificationUnavailable,

  /// `PAY-002`/`PAY-011` — the lineage is actively owned by another account.
  subscriptionOwnedByAnotherAccount,

  /// `PAY-003`/`PAY-009` — the purchase or subscription is not terminal yet.
  purchasePending,

  /// `PAY-004` — the client product reference disagrees with the receipt.
  productMismatch,

  /// `PAY-005` — no plan exists for the provided product reference.
  planNotFound,

  /// `PAY-006` — the payment verification request limit was reached.
  paymentVerificationLimit,

  /// `PAY-007` — the payment gateway or upstream provider is unavailable.
  paymentGatewayUnavailable,

  /// `PAY-008` — the payload failed signature verification.
  invalidPaymentSignature,

  /// `PAY-010` — the entitlement ticket could not be generated or signed.
  entitlementTicketFailed,

  // ---------------------------------------------------------------------------
  // Store / purchase — client-side, raised by the IAP layer not the backend
  // ---------------------------------------------------------------------------

  /// The store purchase attempt itself failed before any receipt existed.
  purchaseFailed,

  /// A restore found no purchases belonging to this store account.
  noPurchasesToRestore,

  /// The product catalog could not be loaded from the store.
  catalogUnavailable,

  /// The backend accepted the receipt but reported no active entitlement.
  notEntitled,

  // ---------------------------------------------------------------------------
  // Quota / rate limiting
  // ---------------------------------------------------------------------------

  /// `QUOTA-001` — a generic quota or throttle was exceeded, with no status
  /// specific enough to say which kind.
  quotaExceeded,

  /// `QUOTA-001` on a 402 — the caller's allowance for this feature is used
  /// up. Waiting or a higher tier restores it.
  ///
  /// Deliberately distinct from [upgradeRequired] even though the backend
  /// sends the same code for both: only the HTTP status separates them, and
  /// they need opposite copy and opposite calls to action.
  quotaExhausted,

  /// `QUOTA-001` on a 429 — the caller's tier allows none of this at all, so
  /// only a subscription unblocks it.
  upgradeRequired,

  /// `QUOTA-002` — the story quota is exhausted.
  storyQuotaExceeded,

  /// `PRAC-002` — the daily affirmation regeneration quota is exhausted.
  affirmationRegenerationLimit,

  /// A `429`/`402` with no business code of its own.
  rateLimited,

  // ---------------------------------------------------------------------------
  // Resource / validation
  // ---------------------------------------------------------------------------

  /// `RES-001` — the resource does not exist or is not the caller's.
  resourceNotFound,

  /// `VAL-001` with no more specific discriminator.
  validationFailed,

  /// `VAL-002` — more goals were selected than allowed.
  tooManyGoals,

  /// `VAL-003` — a goal exceeds the character limit.
  goalTooLong,

  /// `VAL-004` — content is below the minimum length.
  contentTooShort,

  // ---------------------------------------------------------------------------
  // Server / infrastructure
  // ---------------------------------------------------------------------------

  /// `VB-005` — object upload or presigned URL generation failed.
  storageFailure,

  /// `AI-001` — the Vedic/LLM engine is unavailable. Retryable, unlike
  /// [internalServerError].
  aiUnavailable,

  /// Core Vedic reported that it could not generate the chart Film.
  filmGenerationFailed,

  /// The Film response is unreadable or its scenes do not match the chart.
  filmInvalidManifest,

  /// `JOB-001` — a background job could not be dispatched.
  jobDispatchFailed,

  /// `SRV-001` or a bare 5xx.
  internalServerError,

  // ---------------------------------------------------------------------------
  // Fallback
  // ---------------------------------------------------------------------------

  /// The backend refused the call but named no reason this app understands.
  unknown,
}
