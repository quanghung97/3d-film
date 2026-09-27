import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';
import 'package:lifelight/l10n/app_localizations_vi.dart';

void main() {
  final en = AppLocalizationsEn();
  final vi = AppLocalizationsVi();

  group('reason-specific copy', () {
    test('a wrong journal PIN says so rather than "invalid data"', () {
      const failure = AppFailure(AppFailureReason.journalWrongPin);

      expect(failure.displayMessage(en), en.journalPinWrongError);
      expect(failure.displayMessage(vi), vi.journalPinWrongError);
    });

    test('a PIN mismatch names the mismatch', () {
      const failure = AppFailure(AppFailureReason.journalPinMismatch);

      expect(failure.displayMessage(en), en.journalPinMismatchError);
    });

    test('a wrong-account re-auth explains the account, not a 403', () {
      const failure = AppFailure(AppFailureReason.journalAccountMismatch);

      expect(failure.displayMessage(en), en.journalReauthAccountMismatchError);
    });

    test('an expired reset re-auth says the sign-in timed out, not that '
        'onboarding is restricted', () {
      const failure = AppFailure(AppFailureReason.journalReauthRequired);

      expect(failure.displayMessage(en), en.journalReauthExpiredError);
      expect(
        failure.displayMessage(en),
        isNot(en.apiErrorAuthAccessRestricted),
      );
    });

    test('an exhausted allowance and a tier that allows none read '
        'differently', () {
      const exhausted = AppFailure(AppFailureReason.quotaExhausted);
      const upgrade = AppFailure(AppFailureReason.upgradeRequired);

      expect(exhausted.displayMessage(en), en.rectificationQaQuotaExhausted);
      expect(upgrade.displayMessage(en), en.rectificationQaUpgradeRequired);
      expect(
        exhausted.displayMessage(en),
        isNot(upgrade.displayMessage(en)),
      );
    });

    test('a revoked session says sign in again, never "no permission"', () {
      const failure = AppFailure(AppFailureReason.revokedSession);

      expect(failure.displayMessage(en), en.apiErrorAuthSessionRevoked);
    });

    test('a restore with nothing to restore says so', () {
      const failure = AppFailure(AppFailureReason.noPurchasesToRestore);

      // The paywall's own copy, so moving this mapping out of the screen's
      // error-code switch does not silently reword the toast the user sees.
      expect(failure.displayMessage(en), en.paywallNoPurchases);
    });

    test('a retryable store verification outage blames the gateway', () {
      const failure = AppFailure(AppFailureReason.storeVerificationUnavailable);

      expect(failure.displayMessage(en), en.apiErrorPaymentGatewayUnavailable);
    });

    test('a rejected store claim blames the receipt', () {
      const failure = AppFailure(AppFailureReason.storeClaimInvalid);

      expect(failure.displayMessage(en), en.apiErrorPaymentInvalidReceipt);
    });
  });

  group('category fallback', () {
    test('every reason resolves to non-empty copy in both locales', () {
      for (final reason in AppFailureReason.values) {
        final failure = AppFailure(reason);
        expect(
          failure.displayMessage(en),
          isNotEmpty,
          reason: 'en ${reason.name}',
        );
        expect(
          failure.displayMessage(vi),
          isNotEmpty,
          reason: 'vi ${reason.name}',
        );
      }
    });

    test('copy is actually localized, not a single hardcoded language', () {
      for (final reason in AppFailureReason.values) {
        final failure = AppFailure(reason);
        expect(
          failure.displayMessage(vi),
          isNot(failure.displayMessage(en)),
          reason: 'vi copy must differ from en for ${reason.name}',
        );
      }
    });

    test('a transport failure offers the network message', () {
      expect(
        const AppFailure(AppFailureReason.network).displayMessage(en),
        en.apiErrorNetwork,
      );
      expect(
        const AppFailure(AppFailureReason.timeout).displayMessage(en),
        en.apiErrorTimeout,
      );
    });

    test('an unknown reason falls back to the generic message', () {
      expect(
        const AppFailure(AppFailureReason.unknown).displayMessage(en),
        en.apiErrorGeneric,
      );
    });
  });

  group('nullable helper', () {
    test('a null failure uses the generic message', () {
      const AppFailure? failure = null;

      expect(failure.displayMessageOrGeneric(en), en.somethingWentWrong);
    });

    test('a present failure uses its own message', () {
      const failure = AppFailure(AppFailureReason.journalWrongPin);

      expect(failure.displayMessageOrGeneric(en), en.journalPinWrongError);
    });
  });

  group('no backend copy can be rendered', () {
    test('copy comes only from the passed AppLocalizations', () {
      // Two locales through the same failure prove the string is resolved from
      // the argument, so there is no path for a cached backend sentence.
      const failure = AppFailure(AppFailureReason.quotaExceeded);
      final messages = <AppLocalizations>[
        en,
        vi,
      ].map(failure.displayMessage).toSet();

      expect(messages, hasLength(2));
    });
  });
}
