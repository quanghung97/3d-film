import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/failures/api_exception_failure_mapping.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';

void main() {
  test('AUTH-015 requires reactivation consent, not session teardown', () {
    final failure = _failureFor(status: 409, code: 'AUTH-015');
    expect(failure.reason, AppFailureReason.accountReactivationRequired);
    expect(failure.requiresSignOut, isFalse);
  });

  group('transport', () {
    test('a connection error maps to network', () {
      final failure = ApiException.error(
        _dio(type: DioExceptionType.connectionError),
      ).toAppFailure();

      expect(failure.reason, AppFailureReason.network);
      expect(failure.category, AppFailureCategory.transport);
    });

    test('a socket failure with no Dio type still maps to network', () {
      final failure = ApiException.error(
        _dio(type: DioExceptionType.unknown, error: const SocketException('')),
      ).toAppFailure();

      expect(failure.reason, AppFailureReason.network);
    });

    test('each timeout type maps to timeout', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(
          ApiException.error(_dio(type: type)).toAppFailure().reason,
          AppFailureReason.timeout,
          reason: '$type',
        );
      }
    });

    test('a cancellation maps to cancelled and is not surfaced', () {
      final failure = ApiException.error(
        _dio(type: DioExceptionType.cancel),
      ).toAppFailure();

      expect(failure.reason, AppFailureReason.cancelled);
      expect(failure.isCancelled, isTrue);
    });
  });

  group('session', () {
    test('AUTH-001 requires signing out', () {
      final failure = _failureFor(status: 401, code: 'AUTH-001');

      expect(failure.reason, AppFailureReason.invalidSession);
      expect(failure.requiresSignOut, isTrue);
    });

    test('AUTH-009 and AUTH-010 both mean the credential is dead', () {
      expect(
        _failureFor(status: 401, code: 'AUTH-009').reason,
        AppFailureReason.revokedSession,
      );
      expect(
        _failureFor(status: 401, code: 'AUTH-010').reason,
        AppFailureReason.revokedSession,
      );
    });

    test('a bare 401 with no envelope still ends the session', () {
      final failure = _failureFor(status: 401);

      expect(failure.reason, AppFailureReason.unnamedSessionEnd);
      expect(failure.requiresSignOut, isTrue);
    });

    test('AUTH-003 is an access restriction, never a dead session', () {
      final failure = _failureFor(status: 401, code: 'AUTH-003');

      expect(failure.reason, AppFailureReason.accessRestricted);
      expect(failure.requiresSignOut, isFalse);
    });
  });

  group('journal gate', () {
    test('AUTH-013 requires the PIN without ending the session', () {
      final failure = _failureFor(status: 401, code: 'AUTH-013');

      expect(failure.reason, AppFailureReason.journalUnlockRequired);
      expect(failure.requiresJournalUnlock, isTrue);
      expect(failure.requiresSignOut, isFalse);
    });

    test('VAL-001 journal_pin_required requires the PIN screen too', () {
      final failure = _failureFor(
        status: 400,
        code: 'VAL-001',
        meta: const {'reason': 'journal_pin_required'},
      );

      expect(failure.reason, AppFailureReason.journalPinRequired);
      expect(failure.requiresJournalUnlock, isTrue);
    });

    test('AUTH-004 carries the parsed lockout deadline', () {
      final failure = _failureFor(
        status: 423,
        code: 'AUTH-004',
        meta: const {'lockedUntil': '2026-09-28T10:00:00.000Z'},
      );

      expect(failure.reason, AppFailureReason.journalLockedOut);
      expect(failure.isJournalLockedOut, isTrue);
      expect(failure.lockedUntil, DateTime.utc(2026, 9, 28, 10));
    });

    test('an unparseable lockout deadline degrades to no countdown', () {
      final failure = _failureFor(
        status: 423,
        code: 'AUTH-004',
        meta: const {'lockedUntil': 'not-a-timestamp'},
      );

      expect(failure.reason, AppFailureReason.journalLockedOut);
      expect(failure.lockedUntil, isNull);
    });

    test('a wrong unlock PIN carries the remaining attempts', () {
      final failure = _failureFor(
        status: 400,
        code: 'VAL-001',
        meta: const {'reason': 'wrong_pin', 'attemptsLeft': 2},
      );

      expect(failure.reason, AppFailureReason.journalWrongPin);
      expect(failure.attemptsLeft, 2);
    });

    test('attemptsLeft is null, not zero, when the backend omits it', () {
      final failure = _failureFor(
        status: 400,
        code: 'VAL-001',
        meta: const {'reason': 'wrong_pin'},
      );

      expect(failure.attemptsLeft, isNull);
    });

    test('a wrong current PIN in a change is its own reason', () {
      final failure = _failureFor(
        status: 400,
        code: 'VAL-001',
        meta: const {'reason': 'wrong_current_pin', 'attemptsLeft': 1},
      );

      expect(failure.reason, AppFailureReason.journalWrongCurrentPin);
      expect(failure.attemptsLeft, 1);
    });

    test('an already-set PIN is distinguishable from generic validation', () {
      final failure = _failureFor(
        status: 400,
        code: 'VAL-001',
        meta: const {'reason': 'journal_pin_already_set'},
      );

      expect(failure.reason, AppFailureReason.journalPinAlreadySet);
    });

    test('AUTH-003 reauth_required is the reset re-auth demand', () {
      final failure = _failureFor(
        status: 403,
        code: 'AUTH-003',
        meta: const {'reason': 'reauth_required'},
      );

      expect(failure.reason, AppFailureReason.journalReauthRequired);
    });

    test('AUTH-003 account_mismatch is the wrong-account re-auth', () {
      final failure = _failureFor(
        status: 403,
        code: 'AUTH-003',
        meta: const {'reason': 'account_mismatch'},
      );

      expect(failure.reason, AppFailureReason.journalAccountMismatch);
    });
  });

  group('quota and access', () {
    test('QUOTA-001 splits on status: 402 means the allowance ran out', () {
      // The backend returns the same code for both, and only the status
      // separates "you have used your allowance" from "your tier allows none
      // at all" — which need opposite copy and opposite CTAs.
      final failure = _failureFor(status: 402, code: 'QUOTA-001');

      expect(failure.reason, AppFailureReason.quotaExhausted);
      expect(failure.isQuotaExceeded, isTrue);
    });

    test('QUOTA-001 on a 429 means the tier allows none at all', () {
      final failure = _failureFor(status: 429, code: 'QUOTA-001');

      expect(failure.reason, AppFailureReason.upgradeRequired);
      expect(failure.isQuotaExceeded, isTrue);
    });

    test('QUOTA-001 with no usable status stays the generic quota reason', () {
      final failure = _failureFor(status: 400, code: 'QUOTA-001');

      expect(failure.reason, AppFailureReason.quotaExceeded);
    });

    test('a 402 with no code is still a quota failure', () {
      final failure = _failureFor(status: 402);

      expect(failure.reason, AppFailureReason.rateLimited);
      expect(failure.isQuotaExceeded, isTrue);
    });

    test('a 429 carries its retry-after cooldown', () {
      final failure = _failureFor(
        status: 429,
        headers: const {
          'retry-after': ['30'],
        },
      );

      expect(failure.retryAfter, const Duration(seconds: 30));
    });

    test('PREMIUM_REQUIRED is an entitlement demand, not a quota', () {
      final failure = _failureFor(status: 403, code: 'PREMIUM_REQUIRED');

      expect(failure.reason, AppFailureReason.premiumRequired);
      expect(failure.isPremiumRequired, isTrue);
      expect(failure.isQuotaExceeded, isFalse);
    });
  });

  group('validation, conflict and resource', () {
    test('a plain VAL-001 is generic validation', () {
      final failure = _failureFor(status: 422, code: 'VAL-001');

      expect(failure.reason, AppFailureReason.validationFailed);
      expect(failure.category, AppFailureCategory.validation);
    });

    test('a 422 with no code is still validation', () {
      expect(
        _failureFor(status: 422).reason,
        AppFailureReason.validationFailed,
      );
    });

    test('RES-002 is a conflict the UI can branch on', () {
      final failure = _failureFor(status: 409, code: 'RES-002');

      expect(failure.reason, AppFailureReason.invalidResourceState);
      expect(failure.isConflict, isTrue);
    });

    test('a 409 with no code is still a conflict', () {
      expect(_failureFor(status: 409).isConflict, isTrue);
    });

    test('RES-001 is not found', () {
      final failure = _failureFor(status: 404, code: 'RES-001');

      expect(failure.reason, AppFailureReason.resourceNotFound);
      expect(failure.category, AppFailureCategory.notFound);
    });
  });

  group('server', () {
    test('AI-001 is the retryable server failure', () {
      final failure = _failureFor(status: 503, code: 'AI-001');

      expect(failure.reason, AppFailureReason.aiUnavailable);
      expect(failure.isRetryableServerFailure, isTrue);
    });

    test('SRV-001 is not retryable', () {
      final failure = _failureFor(status: 500, code: 'SRV-001');

      expect(failure.reason, AppFailureReason.internalServerError);
      expect(failure.isRetryableServerFailure, isFalse);
    });

    test('a bare 500 maps to the generic server failure', () {
      expect(
        _failureFor(status: 500).reason,
        AppFailureReason.internalServerError,
      );
    });

    test('PAY-001 on a 503 is a retryable verification outage', () {
      final failure = _failureFor(status: 503, code: 'PAY-001');

      expect(failure.reason, AppFailureReason.storeVerificationUnavailable);
      expect(failure.isRetryableServerFailure, isTrue);
    });

    test('PAY-001 on a 400 is a rejected claim', () {
      expect(
        _failureFor(status: 400, code: 'PAY-001').reason,
        AppFailureReason.storeClaimInvalid,
      );
    });
  });

  group('unknown', () {
    test('an unrecognised business code becomes unknown, not the literal', () {
      final failure = _failureFor(status: 418, code: 'WAT-999');

      expect(failure.reason, AppFailureReason.unknown);
      expect(failure.category, AppFailureCategory.unknown);
    });

    test('a client-side mapping error is a validation-free unknown', () {
      final failure = ApiException.customError(
        errorMessage: 'The server response is missing its data payload.',
      ).toAppFailure();

      expect(failure.reason, AppFailureReason.unknown);
    });
  });

  group('no transport detail survives the boundary', () {
    test('a failure exposes only typed business data', () {
      final failure = _failureFor(
        status: 401,
        code: 'AUTH-001',
        message: 'Your session has expired. Please sign in again.',
      );

      // The value's whole public surface is the reason, its category, the
      // three typed payloads and the derived predicates. A backend-authored
      // English sentence has no way out of the data layer.
      expect(failure.toString(), 'AppFailure(invalidSession)');
    });

    test('equal reasons and payloads compare equal', () {
      expect(
        _failureFor(status: 401, code: 'AUTH-001', message: 'one'),
        _failureFor(status: 401, code: 'AUTH-001', message: 'two'),
      );
    });
  });
}

AppFailure _failureFor({
  required int status,
  String? code,
  String? message,
  Map<String, dynamic>? meta,
  Map<String, List<String>>? headers,
}) => ApiException.error(
  _dio(
    statusCode: status,
    headers: headers,
    data: <String, dynamic>{
      'success': false,
      'message': ?message,
      'data': null,
      if (code != null)
        'error': <String, dynamic>{
          'code': code,
          'fields': const <String, dynamic>{},
          'meta': ?meta,
        },
    },
  ),
).toAppFailure();

DioException _dio({
  int? statusCode,
  Object? data,
  Object? error,
  DioExceptionType type = DioExceptionType.badResponse,
  Map<String, List<String>>? headers,
}) {
  final requestOptions = RequestOptions(path: '/journal/pin/unlock');
  return DioException(
    requestOptions: requestOptions,
    type: type,
    error: error,
    response: statusCode == null
        ? null
        : Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: statusCode,
            data: data,
            headers: headers == null ? null : Headers.fromMap(headers),
          ),
  );
}
