import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/l10n/app_localizations.dart';

/// Localized, UI-ready copy for an [AppFailure].
///
/// Lives in presentation, not `domain/`, because picking words is a UI concern
/// and needs generated localizations. The failure value itself carries no
/// message, so this is the only place a failure becomes something readable —
/// which is what keeps backend-authored English out of the app's surfaces.
///
/// Callers pass their own `AppLocalizations.of(context)!` so the copy follows
/// the locale of the widget that renders it.
extension AppFailureDisplay on AppFailure {
  /// The message to show the user for this failure.
  String displayMessage(AppLocalizations l10n) =>
      _reasonMessage(l10n) ?? _categoryMessage(l10n);

  /// Copy for the reasons whose specific meaning is worth saying out loud.
  String? _reasonMessage(AppLocalizations l10n) => switch (reason) {
    // ------------------------------------------------------------------------
    // Transport
    // ------------------------------------------------------------------------
    AppFailureReason.network => l10n.apiErrorNetwork,
    AppFailureReason.timeout => l10n.apiErrorTimeout,

    // ------------------------------------------------------------------------
    // Session. A dead credential must say "sign in again" rather than imply
    // the user lacks permission.
    // ------------------------------------------------------------------------
    AppFailureReason.invalidSession => l10n.apiErrorAuthInvalidSession,
    AppFailureReason.expiredSession => l10n.apiErrorAuthSessionExpired,
    AppFailureReason.revokedSession => l10n.apiErrorAuthSessionRevoked,
    AppFailureReason.invalidSocialCredential =>
      l10n.apiErrorAuthInvalidSocialCredential,

    // ------------------------------------------------------------------------
    // Access
    // ------------------------------------------------------------------------
    AppFailureReason.accessRestricted => l10n.apiErrorAuthAccessRestricted,
    AppFailureReason.accessDenied => l10n.apiErrorForbidden,
    AppFailureReason.premiumRequired => l10n.apiErrorPremiumRequired,

    // ------------------------------------------------------------------------
    // Conflict
    // ------------------------------------------------------------------------
    AppFailureReason.identityConflict => l10n.apiErrorAuthIdentityConflict,
    AppFailureReason.accountDeletionInProgress =>
      l10n.apiErrorAuthDeletionInProgress,
    AppFailureReason.accountReactivationRequired =>
      l10n.reactivateAccountDescription,
    AppFailureReason.quotaIdentityConflict =>
      l10n.apiErrorAuthQuotaIdentityConflict,
    AppFailureReason.providerAlreadyLinked =>
      l10n.apiErrorAuthProviderAlreadyLinked,
    AppFailureReason.lastSignInMethod => l10n.apiErrorAuthLastSignInMethod,
    AppFailureReason.invalidResourceState => l10n.apiErrorInvalidResourceState,

    // ------------------------------------------------------------------------
    // Journal gate
    // ------------------------------------------------------------------------
    AppFailureReason.journalLockedOut => l10n.apiErrorAuthJournalLocked,
    AppFailureReason.journalWrongPin ||
    AppFailureReason.journalWrongCurrentPin => l10n.journalPinWrongError,
    AppFailureReason.journalPinMismatch => l10n.journalPinMismatchError,
    AppFailureReason.journalAccountMismatch =>
      l10n.journalReauthAccountMismatchError,
    // The re-auth proof expired or was never stamped. The generic AUTH-003
    // copy would read as an onboarding/entitlement problem, which sends the
    // user looking in the wrong place.
    AppFailureReason.journalReauthRequired => l10n.journalReauthExpiredError,

    // ------------------------------------------------------------------------
    // Payment
    // ------------------------------------------------------------------------
    AppFailureReason.storeClaimInvalid => l10n.apiErrorPaymentInvalidReceipt,
    AppFailureReason.storeVerificationUnavailable ||
    AppFailureReason.paymentGatewayUnavailable =>
      l10n.apiErrorPaymentGatewayUnavailable,
    AppFailureReason.subscriptionOwnedByAnotherAccount =>
      l10n.apiErrorSubscriptionOwnedByAnotherAccount,
    AppFailureReason.purchasePending => l10n.apiErrorPaymentPending,
    AppFailureReason.productMismatch => l10n.apiErrorPaymentProductMismatch,
    AppFailureReason.planNotFound => l10n.apiErrorPaymentPlanNotFound,
    AppFailureReason.paymentVerificationLimit =>
      l10n.apiErrorPaymentVerificationLimit,
    AppFailureReason.invalidPaymentSignature => l10n.apiErrorPaymentInvalid,
    AppFailureReason.entitlementTicketFailed =>
      l10n.apiErrorPaymentEntitlementFailed,
    AppFailureReason.purchaseFailed => l10n.paywallPurchaseFailed,
    // `paywallNoPurchases`, not `apiErrorNoPurchases`: the restore flow is the
    // only surface that raises this, and this is the wording it already showed.
    AppFailureReason.noPurchasesToRestore => l10n.paywallNoPurchases,

    // ------------------------------------------------------------------------
    // Quota
    // ------------------------------------------------------------------------
    AppFailureReason.quotaExceeded => l10n.apiErrorQuotaExceeded,
    // Rectification is the only feature that raises the 402/429 split, and
    // these are the sentences it already showed for each.
    AppFailureReason.quotaExhausted => l10n.rectificationQaQuotaExhausted,
    AppFailureReason.upgradeRequired => l10n.rectificationQaUpgradeRequired,
    AppFailureReason.storyQuotaExceeded => l10n.apiErrorStoryQuotaExceeded,
    AppFailureReason.affirmationRegenerationLimit =>
      l10n.apiErrorAffirmationLimit,
    AppFailureReason.rateLimited => l10n.apiErrorRateLimited,

    // ------------------------------------------------------------------------
    // Resource / validation
    // ------------------------------------------------------------------------
    AppFailureReason.resourceNotFound => l10n.apiErrorResourceNotFound,
    AppFailureReason.tooManyGoals => l10n.apiErrorTooManyGoals,
    AppFailureReason.goalTooLong => l10n.apiErrorGoalTooLong,
    AppFailureReason.contentTooShort => l10n.apiErrorContentTooShort,

    // ------------------------------------------------------------------------
    // Server
    // ------------------------------------------------------------------------
    AppFailureReason.storageFailure => l10n.apiErrorStorage,
    AppFailureReason.aiUnavailable => l10n.apiErrorAiUnavailable,
    AppFailureReason.filmGenerationFailed ||
    AppFailureReason.filmInvalidManifest => l10n.filmLoadFailed,
    AppFailureReason.jobDispatchFailed => l10n.apiErrorJobDispatch,
    AppFailureReason.internalServerError => l10n.apiErrorServer,

    // Reasons whose category copy already says the right thing, or which are
    // never rendered (a cancelled request shows nothing at all).
    AppFailureReason.cancelled ||
    AppFailureReason.unnamedSessionEnd ||
    AppFailureReason.journalUnlockRequired ||
    AppFailureReason.journalPinRequired ||
    AppFailureReason.journalPinAlreadySet ||
    AppFailureReason.catalogUnavailable ||
    AppFailureReason.notEntitled ||
    AppFailureReason.validationFailed ||
    AppFailureReason.unknown => null,
  };

  String _categoryMessage(AppLocalizations l10n) => switch (category) {
    AppFailureCategory.transport => l10n.apiErrorNetwork,
    AppFailureCategory.session => l10n.apiErrorAuthSessionExpired,
    AppFailureCategory.access => l10n.apiErrorForbidden,
    AppFailureCategory.conflict => l10n.apiErrorConflict,
    AppFailureCategory.quota => l10n.apiErrorRateLimited,
    AppFailureCategory.validation => l10n.apiErrorValidation,
    AppFailureCategory.journalGate => l10n.apiErrorLocked,
    AppFailureCategory.payment => l10n.paywallPurchaseFailed,
    AppFailureCategory.notFound => l10n.apiErrorNotFound,
    AppFailureCategory.server => l10n.apiErrorServer,
    AppFailureCategory.unknown => l10n.apiErrorGeneric,
  };
}

/// Convenience for the many screens whose state holds a nullable failure.
extension NullableAppFailureDisplay on AppFailure? {
  /// The message for this failure, or the generic fallback when there is none.
  String displayMessageOrGeneric(AppLocalizations l10n) =>
      this?.displayMessage(l10n) ?? l10n.somethingWentWrong;
}
