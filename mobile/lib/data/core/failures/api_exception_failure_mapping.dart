import 'dart:io';

import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/constants/app_status_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';

/// The one place a transport-level [ApiException] becomes the typed
/// [AppFailure] that leaves the data layer.
///
/// Every repository funnels its single `catch` through here, so the backend
/// `code`/`meta` vocabulary is interpreted exactly once. Above this line no
/// layer knows that `AUTH-013` or `meta['reason']` exist.
extension ApiExceptionFailureMapping on ApiException {
  /// Translates this transport failure into its business [AppFailure].
  AppFailure toAppFailure() => AppFailure(
    _reason,
    lockedUntil: lockedUntil,
    attemptsLeft: attemptsLeft,
    retryAfter: retryAfter,
  );

  AppFailureReason get _reason {
    // Transport verdicts win: a cancelled or offline request has no envelope
    // to interpret, and a stale `code` must not outrank "never sent".
    final transport = switch (kind) {
      ApiExceptionKind.cancelled => AppFailureReason.cancelled,
      ApiExceptionKind.timeout => AppFailureReason.timeout,
      ApiExceptionKind.network => AppFailureReason.network,
      _ => null,
    };
    if (transport != null) return transport;

    // A socket failure raised outside Dio (a local store, a non-Dio client)
    // arrives as `client`, but it is still "the device could not reach the
    // network" and must offer the retry affordance rather than a dead end.
    if (kind == ApiExceptionKind.client && exception is SocketException) {
      return AppFailureReason.network;
    }

    return _reasonForCode() ?? _reasonForKind();
  }

  /// The business reason named by the backend's own code, refined by the
  /// `meta` discriminator where one code covers several conditions.
  AppFailureReason? _reasonForCode() => switch (code) {
    // ------------------------------------------------------------------------
    // Session
    // ------------------------------------------------------------------------
    AppErrorCodeConstants.invalidSession => AppFailureReason.invalidSession,

    AppErrorCodeConstants.invalidRefreshToken =>
      AppFailureReason.expiredSession,

    AppErrorCodeConstants.sessionRevoked ||
    AppErrorCodeConstants.refreshTokenReuse => AppFailureReason.revokedSession,

    AppErrorCodeConstants.invalidSocialCredential =>
      AppFailureReason.invalidSocialCredential,

    // ------------------------------------------------------------------------
    // Access control. AUTH-003 is overloaded: the journal reset flow reuses it
    // to demand a fresh IdP re-auth, and those two cannot share a reason
    // because one sends the user to re-auth and the other only explains a
    // restriction.
    // ------------------------------------------------------------------------
    AppErrorCodeConstants.accessRestricted => switch (_metaReason) {
      'reauth_required' => AppFailureReason.journalReauthRequired,
      'account_mismatch' => AppFailureReason.journalAccountMismatch,
      _ => AppFailureReason.accessRestricted,
    },

    AppErrorCodeConstants.accessDenied => AppFailureReason.accessDenied,

    AppErrorCodeConstants.premiumRequired => AppFailureReason.premiumRequired,

    // ------------------------------------------------------------------------
    // Conflict
    // ------------------------------------------------------------------------
    AppErrorCodeConstants.identityConflict => AppFailureReason.identityConflict,

    AppErrorCodeConstants.accountDeletionInProgress =>
      AppFailureReason.accountDeletionInProgress,

    AppErrorCodeConstants.accountReactivationRequired =>
      AppFailureReason.accountReactivationRequired,

    AppErrorCodeConstants.quotaIdentityConflict =>
      AppFailureReason.quotaIdentityConflict,

    AppErrorCodeConstants.providerAlreadyLinked =>
      AppFailureReason.providerAlreadyLinked,

    AppErrorCodeConstants.lastSignInMethod => AppFailureReason.lastSignInMethod,

    AppErrorCodeConstants.invalidResourceState =>
      AppFailureReason.invalidResourceState,

    // ------------------------------------------------------------------------
    // Journal gate
    // ------------------------------------------------------------------------
    AppErrorCodeConstants.journalTemporarilyLocked =>
      AppFailureReason.journalLockedOut,

    AppErrorCodeConstants.journalUnlockRequired =>
      AppFailureReason.journalUnlockRequired,

    // VAL-001 is the backend's catch-all validation code; `meta.reason` is the
    // only thing separating "no PIN yet" from "wrong PIN" from a malformed
    // request, and each drives a different screen.
    AppErrorCodeConstants.validationFailed => switch (_metaReason) {
      'journal_pin_required' => AppFailureReason.journalPinRequired,
      'wrong_pin' => AppFailureReason.journalWrongPin,
      'wrong_current_pin' => AppFailureReason.journalWrongCurrentPin,
      'pin_mismatch' => AppFailureReason.journalPinMismatch,
      'journal_pin_already_set' => AppFailureReason.journalPinAlreadySet,
      _ => AppFailureReason.validationFailed,
    },

    // ------------------------------------------------------------------------
    // Payment. PAY-001 splits on status: a 503 is a retryable verification
    // outage, anything else is a rejected claim.
    // ------------------------------------------------------------------------
    AppErrorCodeConstants.storeClaimInvalid =>
      errorCode == AppStatusCodeConstants.serviceUnavailable
          ? AppFailureReason.storeVerificationUnavailable
          : AppFailureReason.storeClaimInvalid,

    AppErrorCodeConstants.storeClaimOwnedByAnotherAccount ||
    AppErrorCodeConstants.subscriptionOwnedByAnotherAccount =>
      AppFailureReason.subscriptionOwnedByAnotherAccount,

    AppErrorCodeConstants.storeClaimPending ||
    AppErrorCodeConstants.subscriptionNotReady =>
      AppFailureReason.purchasePending,

    AppErrorCodeConstants.productMismatch => AppFailureReason.productMismatch,

    AppErrorCodeConstants.planNotFound => AppFailureReason.planNotFound,

    AppErrorCodeConstants.paymentVerificationLimit =>
      AppFailureReason.paymentVerificationLimit,

    AppErrorCodeConstants.paymentGatewayUnavailable =>
      AppFailureReason.paymentGatewayUnavailable,

    AppErrorCodeConstants.invalidPaymentSignature =>
      AppFailureReason.invalidPaymentSignature,

    AppErrorCodeConstants.entitlementTicketFailed =>
      AppFailureReason.entitlementTicketFailed,

    // ------------------------------------------------------------------------
    // Quota
    // ------------------------------------------------------------------------
    // One code, two meanings, separated only by the status: a 402 means the
    // caller's allowance is used up, a 429 that their tier permits none at
    // all. They need opposite copy, so they cannot share a reason.
    AppErrorCodeConstants.quotaExceeded => switch (errorCode) {
      AppStatusCodeConstants.paymentRequired => AppFailureReason.quotaExhausted,
      AppStatusCodeConstants.tooManyRequests =>
        AppFailureReason.upgradeRequired,
      _ => AppFailureReason.quotaExceeded,
    },

    AppErrorCodeConstants.storyQuotaExceeded =>
      AppFailureReason.storyQuotaExceeded,

    AppErrorCodeConstants.affirmationRegenerationLimit =>
      AppFailureReason.affirmationRegenerationLimit,

    // ------------------------------------------------------------------------
    // Resource / validation
    // ------------------------------------------------------------------------
    AppErrorCodeConstants.resourceNotFound => AppFailureReason.resourceNotFound,

    AppErrorCodeConstants.tooManyGoals => AppFailureReason.tooManyGoals,

    AppErrorCodeConstants.goalTooLong => AppFailureReason.goalTooLong,

    AppErrorCodeConstants.contentTooShort => AppFailureReason.contentTooShort,

    // ------------------------------------------------------------------------
    // Server / infrastructure
    // ------------------------------------------------------------------------
    AppErrorCodeConstants.storageFailure => AppFailureReason.storageFailure,

    AppErrorCodeConstants.aiUnavailable => AppFailureReason.aiUnavailable,

    AppErrorCodeConstants.jobDispatchFailed =>
      AppFailureReason.jobDispatchFailed,

    AppErrorCodeConstants.internalServerError =>
      AppFailureReason.internalServerError,

    // A code this build does not know must not travel on as a literal.
    _ => null,
  };

  /// Fallback for a response the backend gave no usable business code for.
  AppFailureReason _reasonForKind() => switch (kind) {
    // A bare 401 carries no evidence the session is still usable, so it ends
    // it — matching `requiresForceLogout`'s treatment of a null code.
    ApiExceptionKind.unauthorized => AppFailureReason.unnamedSessionEnd,

    ApiExceptionKind.forbidden => AppFailureReason.accessDenied,

    ApiExceptionKind.notFound => AppFailureReason.resourceNotFound,

    ApiExceptionKind.validation => AppFailureReason.validationFailed,

    ApiExceptionKind.rateLimited => AppFailureReason.rateLimited,

    ApiExceptionKind.conflict => AppFailureReason.invalidResourceState,

    ApiExceptionKind.locked => AppFailureReason.journalLockedOut,

    ApiExceptionKind.server => AppFailureReason.internalServerError,

    // `client` covers a local mapping/decode error and `badRequest` a 4xx the
    // backend did not explain; neither has a business meaning to report.
    ApiExceptionKind.client ||
    ApiExceptionKind.badRequest ||
    ApiExceptionKind.unknown => AppFailureReason.unknown,

    // Handled by the transport branch in [_reason]; unreachable here.
    ApiExceptionKind.cancelled ||
    ApiExceptionKind.timeout ||
    ApiExceptionKind.network => AppFailureReason.unknown,
  };

  String? get _metaReason {
    final raw = meta['reason'];
    return raw is String ? raw : null;
  }
}
