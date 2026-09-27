import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Localized copy and styling for the reason a session ended.
///
/// The unauthenticated state carries this reason as a sentinel string rather
/// than an [AppFailure] because two of its values (`LOGOUT-001`,
/// `DELETE-001`) describe an action the user took, not a failure — and one
/// (`ONBOARDING-001`) must stay silent.
///
/// Lives in presentation because picking words needs a locale. It used to sit
/// in `core/constants/`, where it reached the generated localizations through
/// the global root-context `l10n` and made `core` depend on the router.
extension SignOutReasonDisplay on String {
  /// The toast copy for an unauthenticated state carrying this reason, or an
  /// empty string when the sign-out should pass silently.
  ///
  /// Only a sign-out the user actually asked for may confirm success; every
  /// other teardown keeps the backend's own meaning.
  String signOutMessage(AppLocalizations l10n) => switch (this) {
    AppErrorCodeConstants.deleteAccountReason => l10n.deleteAccountSuccess,
    AppErrorCodeConstants.logoutReason => l10n.logoutSuccess,

    AppErrorCodeConstants.invalidSession =>
      l10n.apiErrorAuthSessionUnavailable,

    AppErrorCodeConstants.invalidRefreshToken ||
    AppErrorCodeConstants.sessionExpiredReason =>
      l10n.apiErrorAuthSessionExpired,

    AppErrorCodeConstants.sessionRevoked ||
    AppErrorCodeConstants.refreshTokenReuse =>
      l10n.apiErrorAuthSessionRevoked,

    _ => '',
  };

  /// The toast styling for this reason: only a user-initiated sign-out or a
  /// completed account deletion is a success, everything else is a failure.
  AppToastType get signOutToastType =>
      this == AppErrorCodeConstants.logoutReason ||
          this == AppErrorCodeConstants.deleteAccountReason
      ? AppToastType.success
      : AppToastType.error;
}
