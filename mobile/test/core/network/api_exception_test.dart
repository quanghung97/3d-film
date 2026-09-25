import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/l10n/app_localizations_en.dart';

void main() {
  test('parses a top-level error string and code', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 404,
        data: {'error': 'Internal server error', 'code': 'SRV-001'},
        message: 'Dio technical message',
      ),
    );

    expect(exception.kind, ApiExceptionKind.server);
    expect(exception.code, 'SRV-001');
    expect(exception.message, 'Internal server error');
  });

  test('parses a top-level message and code', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 401,
        data: {'message': 'Invalid credentials', 'code': 'AUTH-001'},
      ),
    );

    expect(exception.kind, ApiExceptionKind.unauthorized);
    expect(exception.code, 'AUTH-001');
    expect(exception.message, 'Invalid credentials');
  });

  test('preserves a nested ApiError and its validation fields', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 422,
        data: {
          'message': 'Validation failed',
          'error': {
            'code': 'VALIDATION_ERROR',
            'fields': {
              'email': ['Invalid email'],
            },
          },
        },
      ),
    );

    expect(exception.message, 'Validation failed');
    expect(exception.code, 'VALIDATION_ERROR');
    expect(exception.errorsFor('email'), ['Invalid email']);
    expect(exception.kind, ApiExceptionKind.validation);
  });

  test('prefers a usable top-level message over an error string', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 400,
        data: {
          'message': 'Specific message',
          'error': 'Generic error',
          'code': 'ERR-001',
        },
      ),
    );

    expect(exception.message, 'Specific message');
  });

  test('ignores blank wire values and trims usable message and code', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 404,
        data: {
          'message': '  ',
          'error': '  Backend message  ',
          'code': ' SRV-001 ',
        },
      ),
    );

    expect(exception.message, 'Backend message');
    expect(exception.code, 'SRV-001');
    expect(exception.kind, ApiExceptionKind.server);
  });

  test('prefers the top-level code while preserving nested error fields', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 422,
        data: {
          'message': 'Validation failed',
          'code': 'SRV-001',
          'error': {
            'code': 'VALIDATION_ERROR',
            'fields': {
              'email': ['Invalid email'],
            },
          },
        },
      ),
    );

    expect(exception.code, 'SRV-001');
    expect(exception.errorsFor('email'), ['Invalid email']);
    expect(exception.kind, ApiExceptionKind.server);
  });

  test('does not use Dio technical message for a bad response', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 500,
        data: {'code': 'UNKNOWN-001'},
        message: 'This is a Dio technical message',
      ),
    );

    expect(exception.message, isEmpty);
    expect(
      exception.displayError(AppLocalizationsEn()),
      'Something went wrong on our end.',
    );
  });

  test(
    'does not use Dio technical message for a bad response without data',
    () {
      final exception = ApiException.error(
        _dioException(message: 'This is a Dio technical message'),
      );

      expect(exception.message, isEmpty);
    },
  );

  test('uses a localized message for a known backend code', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 404,
        data: {'error': 'Internal server error', 'code': 'SRV-001'},
      ),
    );

    expect(
      exception.displayError(AppLocalizationsEn()),
      'Something went wrong on our end.',
    );
  });

  test('uses the specific localized message for journal PIN reasons', () {
    final wrongPin = ApiException.fromResponse(
      const ApiResponse<dynamic>(
        success: false,
        message: '',
        error: ApiError(
          code: AppErrorCodeConstants.validationFailed,
          meta: {'reason': 'wrong_pin'},
        ),
      ),
    );
    final mismatch = ApiException.fromResponse(
      const ApiResponse<dynamic>(
        success: false,
        message: '',
        error: ApiError(
          code: AppErrorCodeConstants.validationFailed,
          meta: {'reason': 'pin_mismatch'},
        ),
      ),
    );

    expect(
      wrongPin.displayError(AppLocalizationsEn()),
      'Incorrect PIN. Please try again.',
    );
    expect(
      mismatch.displayError(AppLocalizationsEn()),
      'PINs don’t match. Please try again.',
    );
  });

  test('uses the backend message when the code has no app mapping', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 400,
        data: {'error': 'Invalid credentials', 'code': 'AUTH-UNMAPPED'},
      ),
    );

    expect(exception.displayError(AppLocalizationsEn()), 'Invalid credentials');
  });

  test('uses the response message and code consistently', () {
    final exception = ApiException.fromResponse(
      const ApiResponse<dynamic>(
        success: false,
        message: 'Invalid credentials',
        error: ApiError(code: 'AUTH-UNMAPPED'),
      ),
    );

    expect(exception.code, 'AUTH-UNMAPPED');
    expect(exception.displayError(AppLocalizationsEn()), 'Invalid credentials');
  });

  test('classifies known response codes and leaves unknown codes unknown', () {
    final unauthorized = ApiException.fromResponse(
      const ApiResponse<dynamic>(
        success: false,
        message: '',
        error: ApiError(code: 'AUTH-005'),
      ),
    );
    final unknown = ApiException.fromResponse(
      const ApiResponse<dynamic>(
        success: false,
        message: '',
        error: ApiError(code: 'UNKNOWN-001'),
      ),
    );

    expect(unauthorized.kind, ApiExceptionKind.unauthorized);
    expect(unknown.kind, ApiExceptionKind.unknown);
    expect(unknown.displayError(AppLocalizationsEn()), 'Something went wrong.');
  });

  test('classifies approved Store claim codes by their contract status', () {
    final invalidClaim = ApiException.error(
      _dioException(
        statusCode: 400,
        data: {'error': 'Invalid Store proof', 'code': 'PAY-001'},
      ),
    );
    final retryableClaim = ApiException.error(
      _dioException(
        statusCode: 503,
        data: {'error': 'Store unavailable', 'code': 'PAY-001'},
      ),
    );
    final foreignOwner = ApiException.error(
      _dioException(
        statusCode: 409,
        data: {'error': 'Owned by another account', 'code': 'PAY-002'},
      ),
    );
    final pendingPurchase = ApiException.error(
      _dioException(
        statusCode: 409,
        data: {'error': 'Pending Store purchase', 'code': 'PAY-003'},
      ),
    );
    final quota = ApiException.error(
      _dioException(
        statusCode: 429,
        data: {'error': 'Try later', 'code': 'QUOTA-001'},
      ),
    );

    expect(invalidClaim.kind, ApiExceptionKind.badRequest);
    expect(retryableClaim.kind, ApiExceptionKind.server);
    expect(foreignOwner.kind, ApiExceptionKind.conflict);
    expect(pendingPurchase.kind, ApiExceptionKind.conflict);
    expect(quota.kind, ApiExceptionKind.rateLimited);
  });

  test('classifies transport failures independently of response parsing', () {
    expect(
      ApiException.error(
        _dioException(type: DioExceptionType.connectionError),
      ).kind,
      ApiExceptionKind.network,
    );
    expect(
      ApiException.error(
        _dioException(type: DioExceptionType.connectionTimeout),
      ).kind,
      ApiExceptionKind.timeout,
    );
    expect(
      ApiException.error(_dioException(type: DioExceptionType.cancel)).kind,
      ApiExceptionKind.cancelled,
    );
  });

  test('keeps explicit client-side messages user-facing', () {
    final exception = ApiException.customError(
      errorMessage: 'Sign-in canceled',
    );

    expect(exception.displayError(AppLocalizationsEn()), 'Sign-in canceled');
  });

  test('isAiUnavailable is true only for AI-001, separating it from other '
      'server-kind codes such as SRV-001', () {
    final aiUnavailable = ApiException.error(
      _dioException(
        statusCode: 500,
        data: {'message': 'Model unavailable', 'code': 'AI-001'},
      ),
    );
    final internalError = ApiException.error(
      _dioException(
        statusCode: 500,
        data: {'message': 'Internal error', 'code': 'SRV-001'},
      ),
    );

    expect(aiUnavailable.isAiUnavailable, isTrue);
    expect(aiUnavailable.isServerError, isTrue);
    expect(internalError.isAiUnavailable, isFalse);
    expect(internalError.isServerError, isTrue);
  });

  test('exposes lockedUntil from a journal AUTH-004 body', () {
    // The locked journal screen counts down to this instant. The backend sends
    // it in `error.meta` precisely so the client does not have to parse a
    // localized sentence for a timestamp.
    final exception = ApiException.error(
      _dioException(
        statusCode: 423,
        data: <String, dynamic>{
          'success': false,
          'message': 'Too many incorrect PIN attempts',
          'data': null,
          'error': <String, dynamic>{
            'code': 'AUTH-004',
            'fields': <String, dynamic>{},
            'meta': <String, dynamic>{
              'lockedUntil': '2026-09-21T12:00:00.000Z',
            },
          },
        },
      ),
    );

    expect(exception.code, 'AUTH-004');
    expect(exception.isLocked, isTrue);
    expect(
      exception.lockedUntil,
      DateTime.utc(2026, 9, 21, 12),
    );
  });

  test('exposes attemptsLeft from a wrong-PIN VAL-001 body', () {
    // R-01: the gate shows "N attempts left" so the 3-hour lockout is not the
    // first warning the user gets.
    final exception = ApiException.error(
      _dioException(
        statusCode: 401,
        data: <String, dynamic>{
          'success': false,
          'message': 'Invalid data',
          'data': null,
          'error': <String, dynamic>{
            'code': 'VAL-001',
            'fields': <String, dynamic>{},
            'meta': <String, dynamic>{
              'reason': 'wrong_pin',
              'attemptsLeft': 2,
            },
          },
        },
      ),
    );

    expect(exception.attemptsLeft, 2);
  });

  test('attemptsLeft survives copyWith', () {
    // Regression: copyWith once dropped `meta`, which silently emptied every
    // typed getter reading through it. A cleared countdown looks like "no
    // warning available" rather than a bug.
    final exception = ApiException.error(
      _dioException(
        statusCode: 401,
        data: <String, dynamic>{
          'success': false,
          'message': 'Invalid data',
          'data': null,
          'error': <String, dynamic>{
            'code': 'VAL-001',
            'fields': <String, dynamic>{},
            'meta': <String, dynamic>{
              'reason': 'wrong_pin',
              'attemptsLeft': 1,
            },
          },
        },
      ),
    );

    expect(exception.copyWith(message: 'rewritten').attemptsLeft, 1);
  });

  test('attemptsLeft is null when the backend omitted it', () {
    // The locking throw (AUTH-004) carries `lockedUntil` instead, so a null
    // here must read as "no countdown to show", never as zero attempts.
    final exception = ApiException.error(
      _dioException(
        statusCode: 423,
        data: <String, dynamic>{
          'success': false,
          'message': 'Locked',
          'data': null,
          'error': <String, dynamic>{
            'code': 'AUTH-004',
            'fields': <String, dynamic>{},
            'meta': <String, dynamic>{
              'lockedUntil': '2026-09-21T12:00:00.000Z',
            },
          },
        },
      ),
    );

    expect(exception.attemptsLeft, isNull);
  });

  test('lockedUntil is null when the error carries no meta', () {
    final exception = ApiException.error(
      _dioException(
        statusCode: 400,
        data: <String, dynamic>{
          'success': false,
          'message': 'Bad request',
          'data': null,
          'error': <String, dynamic>{
            'code': 'VAL-001',
            'fields': <String, dynamic>{},
          },
        },
      ),
    );

    expect(exception.lockedUntil, isNull);
  });

  test('AUTH-013 never forces a logout and reads as locked, not unauthorized', () {
    // An idle journal re-lock arrives as a 401, but the session behind it is
    // healthy. Treating it like AUTH-001 would sign the user out of the whole
    // app because their journal tab sat untouched for 15 minutes.
    expect(
      AppErrorCodeConstants.requiresForceLogout(
        AppErrorCodeConstants.journalUnlockRequired,
      ),
      isFalse,
    );
    expect(
      AppErrorCodeConstants.requiresForceLogout(
        AppErrorCodeConstants.invalidSession,
      ),
      isTrue,
      reason: 'AUTH-001 must keep forcing a logout',
    );

    final exception = ApiException.error(
      _dioException(
        statusCode: 401,
        data: <String, dynamic>{
          'success': false,
          'message': 'Your journal is locked. Enter your PIN to continue',
          'data': null,
          'error': <String, dynamic>{
            'code': 'AUTH-013',
            'fields': <String, dynamic>{},
          },
        },
      ),
    );

    expect(exception.code, AppErrorCodeConstants.journalUnlockRequired);
    expect(exception.isLocked, isTrue);
    expect(
      exception.isUnauthorized,
      isFalse,
      reason: 'isUnauthorized drives session teardown and the bounce to sign-in',
    );
  });

  test('copyWith preserves meta when it is not being replaced', () {
    // copyWith is used to re-message an error before showing it; dropping meta
    // there would silently lose the countdown deadline.
    final original = ApiException.error(
      _dioException(
        statusCode: 423,
        data: <String, dynamic>{
          'success': false,
          'message': 'locked',
          'data': null,
          'error': <String, dynamic>{
            'code': 'AUTH-004',
            'fields': <String, dynamic>{},
            'meta': <String, dynamic>{
              'lockedUntil': '2026-09-21T12:00:00.000Z',
            },
          },
        },
      ),
    );

    final copy = original.copyWith(message: 'Rephrased');

    expect(copy.message, 'Rephrased');
    expect(copy.lockedUntil, DateTime.utc(2026, 9, 21, 12));
  });

  test('lockedUntil is null rather than throwing on an unparseable value', () {
    // A malformed timestamp must degrade to "no countdown", not crash the
    // error path that is already handling a failure.
    final exception = ApiException.error(
      _dioException(
        statusCode: 423,
        data: <String, dynamic>{
          'success': false,
          'message': 'locked',
          'data': null,
          'error': <String, dynamic>{
            'code': 'AUTH-004',
            'fields': <String, dynamic>{},
            'meta': <String, dynamic>{'lockedUntil': 'not-a-timestamp'},
          },
        },
      ),
    );

    expect(exception.lockedUntil, isNull);
    expect(exception.isLocked, isTrue);
  });
}

DioException _dioException({
  int? statusCode,
  Object? data,
  DioExceptionType type = DioExceptionType.badResponse,
  String? message,
}) {
  final requestOptions = RequestOptions(path: '/auth/social');
  return DioException(
    requestOptions: requestOptions,
    type: type,
    message: message,
    response: statusCode == null
        ? null
        : Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: statusCode,
            data: data,
          ),
  );
}
