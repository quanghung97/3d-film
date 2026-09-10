import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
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
