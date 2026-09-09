import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Coarse category used to pick a UI-safe message and to drive UI branching
/// (retry button, login prompt, field errors, ...). The UI must switch on
/// [ApiException.kind]/its convenience getters — never on a literal
/// [ApiException.errorCode].
enum ApiExceptionKind {
  client,
  cancelled,
  timeout,
  network,
  unauthorized,
  forbidden,
  notFound,
  validation,
  rateLimited,
  badRequest,
  server,
  unknown,
}

/// Canonical error type surfaced by every repository.
///
/// Repositories wrap any failure in a single `try/catch` and rethrow as an
/// [ApiException] so the upper layers never see a raw [DioException] or a
/// decode error.
@immutable
class ApiException implements Exception {
  const ApiException._({
    required this.message,
    this.errorCode = 0,
    this.code,
    this.fields = const {},
    this.requestId,
    this.retryAfter,
    this.kind = ApiExceptionKind.unknown,
    this.exception = '',
    this.networkError,
    this.stackTrace,
  });

  /// Numeric status code (backend `statusCode` if present, else the HTTP
  /// status). `0` when no transport-level status is available.
  final int errorCode;

  /// Localized/ready-for-toast message. Prefer [displayError] over reading
  /// this directly — [displayError] falls back to a generic message when
  /// [message] is empty.
  final String message;

  /// Symbolic backend error code (e.g. `VALIDATION_ERROR`).
  final String? code;

  /// 422 field-level validation errors.
  final Map<String, List<String>> fields;

  /// `X-Request-Id` echoed back for crash reports, when present.
  final String? requestId;

  /// 429 retry-after cooldown, when present.
  final Duration? retryAfter;

  /// UI-facing category. Branch on this, never on [errorCode].
  final ApiExceptionKind kind;

  /// The original throwable that produced this exception (for logging).
  final Object exception;

  /// The originating [DioException], when [exception] came from Dio.
  final DioException? networkError;

  final StackTrace? stackTrace;

  /// Wire-level constructor: classifies a raw [DioException].
  factory ApiException({
    required DioException exception,
    StackTrace? stackTrace,
  }) {
    final response = exception.response;
    final status = response?.statusCode;
    final parsed = _parseErrorBody(response?.data);
    return ApiException._(
      message:
          parsed.message ??
          (response == null && exception.type != DioExceptionType.badResponse
              ? exception.message ?? ''
              : ''),
      errorCode: status ?? 0,
      code: parsed.code,
      fields: parsed.fields,
      requestId: response?.headers.value('x-request-id'),
      retryAfter: _retryAfter(response),
      kind: _kindForDio(exception, status, parsed.code),
      exception: exception,
      networkError: exception,
      stackTrace: stackTrace,
    );
  }

  /// Build a client-side error (e.g. a missing required field while mapping a
  /// response to a domain entity) without a backend code.
  factory ApiException.customError({
    int? errorCode,
    String? errorMessage,
    String? code,
    Map<String, List<String>>? fields,
  }) => ApiException._(
    message: errorMessage ?? '',
    errorCode: errorCode ?? 0,
    code: code,
    fields: fields ?? const {},
    kind: ApiExceptionKind.client,
  );

  /// The `success: false` envelope path — the backend answered but the
  /// business call failed.
  factory ApiException.fromResponse(ApiResponse<dynamic> response) {
    final error = response.error;
    return ApiException._(
      message: _usableString(response.message) ?? '',
      code: _usableString(error?.code),
      fields: error?.fields ?? const {},
      kind: _kindForCode(error?.code) ?? ApiExceptionKind.unknown,
    );
  }

  /// Build from an arbitrary thrown object. Classifies Dio and non-Dio alike;
  /// an existing [ApiException] is returned unchanged (idempotent), so this
  /// is safe to call from the single outer `catch` in every repository.
  factory ApiException.error(Object error, [StackTrace? stackTrace]) {
    if (error is ApiException) return error;
    if (error is DioException) {
      return ApiException(exception: error, stackTrace: stackTrace);
    }

    if (error is PlatformException) {
      return ApiException._(
        message: error.message ?? '',
        kind: ApiExceptionKind.client,
        exception: error,
        stackTrace: stackTrace,
      );
    }

    return ApiException._(
      message: error.toString(),
      kind: ApiExceptionKind.client,
      exception: error,
      stackTrace: stackTrace,
    );
  }

  /// Professional, UI-ready string. Falls back to a localized generic
  /// per-category message when [message] is empty. Callers must have an
  /// [AppLocalizations] instance in scope (e.g. `AppLocalizations.of(context)!`)
  /// since this class has no [BuildContext] of its own.
  String displayError(AppLocalizations l10n) {
    // Stable app mappings take precedence over backend copy, then kind-level
    // localization supplies the safe fallback when no message is usable.
    final localizedCodeMessage = _localizedMessageForCode(l10n, code);
    if (localizedCodeMessage != null) return localizedCodeMessage;

    final normalizedMessage = _normalizeMessage(message);
    if (normalizedMessage != null) return normalizedMessage;

    return switch (kind) {
      ApiExceptionKind.network => l10n.apiErrorNetwork,
      ApiExceptionKind.timeout => l10n.apiErrorTimeout,
      ApiExceptionKind.server => l10n.apiErrorServer,
      ApiExceptionKind.unauthorized => l10n.apiErrorUnauthorized,
      ApiExceptionKind.forbidden => l10n.apiErrorForbidden,
      ApiExceptionKind.notFound => l10n.apiErrorNotFound,
      ApiExceptionKind.validation => l10n.apiErrorValidation,
      ApiExceptionKind.rateLimited => l10n.apiErrorRateLimited,
      ApiExceptionKind.badRequest ||
      ApiExceptionKind.client ||
      ApiExceptionKind.cancelled ||
      ApiExceptionKind.unknown => l10n.apiErrorGeneric,
    };
  }

  bool get isUnauthorized => kind == ApiExceptionKind.unauthorized;
  bool get isForbidden => kind == ApiExceptionKind.forbidden;
  bool get isNotFound => kind == ApiExceptionKind.notFound;
  bool get isValidation => kind == ApiExceptionKind.validation;
  bool get isRateLimited => kind == ApiExceptionKind.rateLimited;
  bool get isTimeout => kind == ApiExceptionKind.timeout;
  bool get isNetwork => kind == ApiExceptionKind.network;
  bool get isServerError => kind == ApiExceptionKind.server;
  bool get isCancelled => kind == ApiExceptionKind.cancelled;

  /// Validation messages for [field] (422 responses), empty when none.
  List<String> errorsFor(String field) => fields[field] ?? const [];

  ApiException copyWith({
    String? message,
    int? errorCode,
    String? code,
    Map<String, List<String>>? fields,
    String? requestId,
    Duration? retryAfter,
    ApiExceptionKind? kind,
    Object? exception,
    DioException? networkError,
    StackTrace? stackTrace,
  }) => ApiException._(
    message: message ?? this.message,
    errorCode: errorCode ?? this.errorCode,
    code: code ?? this.code,
    fields: fields ?? this.fields,
    requestId: requestId ?? this.requestId,
    retryAfter: retryAfter ?? this.retryAfter,
    kind: kind ?? this.kind,
    exception: exception ?? this.exception,
    networkError: networkError ?? this.networkError,
    stackTrace: stackTrace ?? this.stackTrace,
  );

  static Duration? _retryAfter(Response<dynamic>? response) {
    final header = response?.headers.value('retry-after');
    final seconds = header == null ? null : int.tryParse(header);
    return seconds == null ? null : Duration(seconds: seconds);
  }

  static ({String? message, String? code, Map<String, List<String>> fields})
  _parseErrorBody(Object? body) {
    if (body is! Map<String, dynamic>) {
      return (message: null, code: null, fields: const {});
    }

    // Both supported envelopes use the same precedence: a top-level message
    // beats a direct error string, and a top-level code beats a nested code.
    final rawError = body['error'];
    final apiError = rawError is Map<String, dynamic>
        ? ApiError.fromJson(rawError)
        : null;

    return (
      message: _usableString(body['message']) ?? _usableString(rawError),
      code: _usableString(body['code']) ?? _usableString(apiError?.code),
      fields: apiError?.fields ?? const {},
    );
  }

  static String? _usableString(Object? value) {
    if (value is! String) return null;
    final normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }

  static String? _normalizeMessage(String value) {
    final normalized = _usableString(value);
    if (normalized == null) return null;
    return normalized[0].toUpperCase() + normalized.substring(1);
  }

  static String? _localizedMessageForCode(
    AppLocalizations l10n,
    String? code,
  ) => switch (code) {
    'SRV-001' || 'INTERNAL_SERVER_ERROR' => l10n.apiErrorServer,
    'AUTH-005' || 'AUTH-006' => l10n.apiErrorUnauthorized,
    'VAL-001' => l10n.apiErrorValidation,
    'QUOTA-001' => l10n.apiErrorRateLimited,
    _ => null,
  };

  static ApiExceptionKind _kindForDio(
    DioException e,
    int? status,
    String? code,
  ) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiExceptionKind.timeout;
      case DioExceptionType.cancel:
        return ApiExceptionKind.cancelled;
      case DioExceptionType.connectionError:
        return ApiExceptionKind.network;
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }
    if (e.error is SocketException) return ApiExceptionKind.network;
    final backendKind = _kindForCode(code);
    if (backendKind != null) return backendKind;
    return switch (status) {
      401 => ApiExceptionKind.unauthorized,
      403 => ApiExceptionKind.forbidden,
      404 => ApiExceptionKind.notFound,
      422 => ApiExceptionKind.validation,
      429 => ApiExceptionKind.rateLimited,
      400 => ApiExceptionKind.badRequest,
      409 => ApiExceptionKind.badRequest,
      final s? when s >= 500 => ApiExceptionKind.server,
      _ => ApiExceptionKind.unknown,
    };
  }

  static ApiExceptionKind? _kindForCode(String? code) => switch (code) {
    'UNAUTHORIZED' => ApiExceptionKind.unauthorized,
    'AUTH-005' || 'AUTH-006' => ApiExceptionKind.unauthorized,
    'FORBIDDEN' => ApiExceptionKind.forbidden,
    'NOT_FOUND' => ApiExceptionKind.notFound,
    'VALIDATION_ERROR' => ApiExceptionKind.validation,
    'VAL-001' => ApiExceptionKind.validation,
    'QUOTA-001' => ApiExceptionKind.rateLimited,
    'INTERNAL_SERVER_ERROR' || 'SRV-001' => ApiExceptionKind.server,
    _ => null,
  };

  @override
  String toString() =>
      'ApiException(kind: $kind, code: $code, errorCode: $errorCode, '
      'message: $message)';
}
