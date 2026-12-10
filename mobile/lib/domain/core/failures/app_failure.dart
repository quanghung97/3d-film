import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:meta/meta.dart';

/// Coarse category of an [AppFailure], derived from its
/// [AppFailure.reason].
///
/// Exists so display copy and generic UI affordances (retry button, sign-in
/// prompt) have one small switch to fall back on when a screen has no special
/// handling for the specific [AppFailureReason].
enum AppFailureCategory {
  /// The request never reached a verdict: offline, timed out, or cancelled.
  transport,

  /// The credential is dead; the user must sign in again.
  session,

  /// The credential is valid but the action is not permitted.
  access,

  /// Server state disagrees with the request.
  conflict,

  /// A quota or rate limit stopped the request.
  quota,

  /// The request itself was malformed or semantically invalid.
  validation,

  /// The journal PIN gate refused the request.
  journalGate,

  /// A purchase, receipt, or entitlement problem.
  payment,

  /// The addressed resource does not exist.
  notFound,

  /// The backend or an upstream dependency failed.
  server,

  /// No category could be determined.
  unknown,
}

/// The single failure type every repository throws and every BLoC catches.
///
/// Replaces `ApiException` above the data boundary. It deliberately carries no
/// transport object, no HTTP status, no backend `code` string, no raw `meta`
/// map, no backend-authored message, and no cause or stack trace: those are
/// diagnostic inputs, they are consumed and logged inside the data boundary
/// that builds this value, and letting them travel further is what previously
/// leaked English server copy and error-code branching into widgets.
///
/// Everything presentation legitimately needs is typed: the business [reason],
/// its derived [category], and the few semantic payloads that drive real UI —
/// [lockedUntil], [attemptsLeft], and [retryAfter].
@immutable
class AppFailure implements Exception {
  const AppFailure(
    this.reason, {
    this.lockedUntil,
    this.attemptsLeft,
    this.retryAfter,
  });

  /// The specific business reason the call failed.
  final AppFailureReason reason;

  /// When a lockout ends, so a screen can count down to it.
  ///
  /// Only meaningful for [AppFailureReason.journalLockedOut]. `null` means "no
  /// countdown available" — including when the backend sent a deadline that
  /// would not parse, because a malformed value must degrade to "no countdown"
  /// rather than throw inside code that is already handling a failure.
  final DateTime? lockedUntil;

  /// How many attempts remain before a lockout.
  ///
  /// `null` means "unknown", NOT zero: the locking response carries
  /// [lockedUntil] instead, so a caller treating null as 0 would claim the
  /// user is out of tries on every unrelated failure too.
  final int? attemptsLeft;

  /// How long to wait before retrying, from a rate-limit response.
  final Duration? retryAfter;

  /// The coarse bucket [reason] belongs to.
  AppFailureCategory get category => switch (reason) {
    AppFailureReason.network ||
    AppFailureReason.timeout ||
    AppFailureReason.cancelled => AppFailureCategory.transport,

    AppFailureReason.invalidSession ||
    AppFailureReason.expiredSession ||
    AppFailureReason.revokedSession ||
    AppFailureReason.invalidSocialCredential ||
    AppFailureReason.unnamedSessionEnd => AppFailureCategory.session,

    AppFailureReason.accessRestricted ||
    AppFailureReason.accessDenied ||
    AppFailureReason.premiumRequired => AppFailureCategory.access,

    AppFailureReason.identityConflict ||
    AppFailureReason.accountDeletionInProgress ||
    AppFailureReason.accountReactivationRequired ||
    AppFailureReason.quotaIdentityConflict ||
    AppFailureReason.providerAlreadyLinked ||
    AppFailureReason.lastSignInMethod ||
    AppFailureReason.invalidResourceState => AppFailureCategory.conflict,

    AppFailureReason.journalLockedOut ||
    AppFailureReason.journalUnlockRequired ||
    AppFailureReason.journalPinRequired ||
    AppFailureReason.journalWrongPin ||
    AppFailureReason.journalWrongCurrentPin ||
    AppFailureReason.journalPinMismatch ||
    AppFailureReason.journalPinAlreadySet ||
    AppFailureReason.journalReauthRequired ||
    AppFailureReason.journalAccountMismatch => AppFailureCategory.journalGate,

    AppFailureReason.storeClaimInvalid ||
    AppFailureReason.storeVerificationUnavailable ||
    AppFailureReason.subscriptionOwnedByAnotherAccount ||
    AppFailureReason.purchasePending ||
    AppFailureReason.productMismatch ||
    AppFailureReason.planNotFound ||
    AppFailureReason.paymentVerificationLimit ||
    AppFailureReason.paymentGatewayUnavailable ||
    AppFailureReason.invalidPaymentSignature ||
    AppFailureReason.entitlementTicketFailed ||
    AppFailureReason.purchaseFailed ||
    AppFailureReason.noPurchasesToRestore ||
    AppFailureReason.catalogUnavailable ||
    AppFailureReason.notEntitled => AppFailureCategory.payment,

    AppFailureReason.quotaExceeded ||
    AppFailureReason.quotaExhausted ||
    AppFailureReason.upgradeRequired ||
    AppFailureReason.storyQuotaExceeded ||
    AppFailureReason.affirmationRegenerationLimit ||
    AppFailureReason.rateLimited => AppFailureCategory.quota,

    AppFailureReason.resourceNotFound => AppFailureCategory.notFound,

    AppFailureReason.validationFailed ||
    AppFailureReason.tooManyGoals ||
    AppFailureReason.goalTooLong ||
    AppFailureReason.contentTooShort => AppFailureCategory.validation,

    AppFailureReason.storageFailure ||
    AppFailureReason.aiUnavailable ||
    AppFailureReason.filmGenerationFailed ||
    AppFailureReason.filmInvalidManifest ||
    AppFailureReason.jobDispatchFailed ||
    AppFailureReason.internalServerError => AppFailureCategory.server,

    AppFailureReason.unknown => AppFailureCategory.unknown,
  };

  /// The device never got a verdict, so retrying is meaningful.
  bool get isTransport => category == AppFailureCategory.transport;

  /// The caller cancelled; nothing should be surfaced to the user.
  bool get isCancelled => reason == AppFailureReason.cancelled;

  /// The credential is dead and the app must return to sign-in.
  ///
  /// Deliberately excludes [AppFailureReason.accessRestricted] and every
  /// journal-gate reason even though they can arrive on a 401: the session is
  /// still usable, and signing the user out for them would evict a perfectly
  /// good session over an onboarding restriction or an idle journal tab.
  bool get requiresSignOut => category == AppFailureCategory.session;

  /// The journal needs its PIN before content can be read or written.
  ///
  /// Both conditions resolve the same way — send the user to the PIN screen:
  /// the sliding unlock window lapsed, or no PIN has ever been set.
  bool get requiresJournalUnlock =>
      reason == AppFailureReason.journalUnlockRequired ||
      reason == AppFailureReason.journalPinRequired;

  /// The journal is in its post-too-many-attempts lockout.
  bool get isJournalLockedOut => reason == AppFailureReason.journalLockedOut;

  /// Server state disagrees with the request.
  bool get isConflict => category == AppFailureCategory.conflict;

  /// A quota or rate limit stopped the request.
  bool get isQuotaExceeded => category == AppFailureCategory.quota;

  /// The action needs a Premium entitlement the account does not have.
  bool get isPremiumRequired => reason == AppFailureReason.premiumRequired;

  /// The backend failed but a retry could still succeed.
  bool get isRetryableServerFailure =>
      reason == AppFailureReason.aiUnavailable ||
      reason == AppFailureReason.storeVerificationUnavailable ||
      reason == AppFailureReason.paymentGatewayUnavailable;

  @override
  bool operator ==(Object other) =>
      other is AppFailure &&
      other.reason == reason &&
      other.lockedUntil == lockedUntil &&
      other.attemptsLeft == attemptsLeft &&
      other.retryAfter == retryAfter;

  @override
  int get hashCode =>
      Object.hash(reason, lockedUntil, attemptsLeft, retryAfter);

  @override
  String toString() =>
      'AppFailure(${reason.name}'
      '${lockedUntil == null ? '' : ', lockedUntil: $lockedUntil'}'
      '${attemptsLeft == null ? '' : ', attemptsLeft: $attemptsLeft'}'
      '${retryAfter == null ? '' : ', retryAfter: $retryAfter'})';
}
