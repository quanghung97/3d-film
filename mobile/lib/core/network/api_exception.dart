import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/constants/app_status_code_constants.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';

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
  conflict,
  locked,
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
    this.meta = const {},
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

  /// Machine-readable values the backend attached to this error code. Read it
  /// through a typed getter such as [lockedUntil] rather than by key.
  final Map<String, dynamic> meta;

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
      meta: parsed.meta,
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
    Map<String, dynamic>? meta,
  }) => ApiException._(
    message: errorMessage ?? '',
    errorCode: errorCode ?? 0,
    code: code,
    fields: fields ?? const {},
    meta: meta ?? const {},
    kind: ApiExceptionKind.client,
  );

  /// The `success: false` envelope path — the backend answered but the
  /// business call failed.
  factory ApiException.fromResponse(ApiResponse<dynamic> response) {
    final error = response.error;
    final code = _usableString(error?.code);

    return ApiException._(
      message: _usableString(response.message) ?? '',
      code: code,
      fields: error?.fields ?? const {},
      meta: error?.meta ?? const {},
      kind: _kindForCode(code: code) ?? ApiExceptionKind.unknown,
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
    if (code == AppErrorCodeConstants.storeClaimInvalid &&
        kind == ApiExceptionKind.server) {
      return l10n.apiErrorPaymentGatewayUnavailable;
    }

    final localizedJournalMessage = _localizedJournalMessageForMeta(l10n);
    if (localizedJournalMessage != null) {
      return localizedJournalMessage;
    }

    final localizedCodeMessage = _localizedMessageForCode(l10n, code);
    if (localizedCodeMessage != null) {
      return localizedCodeMessage;
    }

    final normalizedMessage = _normalizeMessage(message);
    if (normalizedMessage != null) {
      return normalizedMessage;
    }

    if (code == PaywallErrorCode.noPurchases) {
      return l10n.apiErrorNoPurchases;
    }

    return switch (kind) {
      ApiExceptionKind.network => l10n.apiErrorNetwork,
      ApiExceptionKind.timeout => l10n.apiErrorTimeout,
      ApiExceptionKind.server => l10n.apiErrorServer,
      ApiExceptionKind.unauthorized => l10n.apiErrorUnauthorized,
      ApiExceptionKind.forbidden => l10n.apiErrorForbidden,
      ApiExceptionKind.notFound => l10n.apiErrorNotFound,
      ApiExceptionKind.validation => l10n.apiErrorValidation,
      ApiExceptionKind.rateLimited => l10n.apiErrorRateLimited,
      ApiExceptionKind.conflict => l10n.apiErrorConflict,
      ApiExceptionKind.locked => l10n.apiErrorLocked,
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
  bool get isConflict => kind == ApiExceptionKind.conflict;
  bool get isLocked => kind == ApiExceptionKind.locked;

  /// When the journal PIN lockout (`AUTH-004`) ends, so the locked screen can
  /// count down to it. `null` when the backend sent no deadline, or sent one
  /// that will not parse — a malformed value degrades to "no countdown"
  /// rather than throwing inside code that is already handling a failure.
  DateTime? get lockedUntil {
    final raw = meta['lockedUntil'];
    return raw is String ? DateTime.tryParse(raw) : null;
  }

  /// How many PIN attempts remain before the journal locks (R-01), from a
  /// `VAL-001` wrong-PIN refusal.
  ///
  /// `null` means "no countdown to show", NOT zero — the locking response is
  /// `AUTH-004` and carries [lockedUntil] instead, so a caller that treated
  /// null as 0 would claim the user is out of tries on every other error too.
  int? get attemptsLeft {
    final raw = meta['attemptsLeft'];
    return raw is int ? raw : null;
  }

  /// True only for `AI-001`/`aiUnavailable` — the retryable subset of
  /// [ApiExceptionKind.server], which also holds the non-retryable
  /// `SRV-001`. Callers that must distinguish the two (e.g. the
  /// rectification SSE stream) use this instead of switching on [code].
  bool get isAiUnavailable => code == AppErrorCodeConstants.aiUnavailable;

  /// Validation messages for [field] (422 responses), empty when none.
  List<String> errorsFor(String field) => fields[field] ?? const [];

  ApiException copyWith({
    String? message,
    int? errorCode,
    String? code,
    Map<String, List<String>>? fields,
    Map<String, dynamic>? meta,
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
    meta: meta ?? this.meta,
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

  static ({
    String? message,
    String? code,
    Map<String, List<String>> fields,
    Map<String, dynamic> meta,
  })
  _parseErrorBody(Object? body) {
    if (body is! Map<String, dynamic>) {
      return (message: null, code: null, fields: const {}, meta: const {});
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
      meta: apiError?.meta ?? const {},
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

  static String? _localizedMessageForCode(AppLocalizations l10n, String? code) {
    return switch (code) {
      // Auth
      AppErrorCodeConstants.invalidSession => l10n.apiErrorAuthInvalidSession,

      AppErrorCodeConstants.identityConflict =>
        l10n.apiErrorAuthIdentityConflict,

      AppErrorCodeConstants.accessRestricted =>
        l10n.apiErrorAuthAccessRestricted,

      AppErrorCodeConstants.accessDenied => l10n.apiErrorForbidden,

      // AUTH-009/010 both mean the credential is dead, not that the user did
      // something wrong — say "sign in again", never "no permission".
      AppErrorCodeConstants.sessionRevoked ||
      AppErrorCodeConstants.refreshTokenReuse =>
        l10n.apiErrorAuthSessionRevoked,

      AppErrorCodeConstants.accountDeletionInProgress =>
        l10n.apiErrorAuthDeletionInProgress,

      AppErrorCodeConstants.quotaIdentityConflict =>
        l10n.apiErrorAuthQuotaIdentityConflict,

      AppErrorCodeConstants.journalTemporarilyLocked =>
        l10n.apiErrorAuthJournalLocked,

      AppErrorCodeConstants.invalidSocialCredential =>
        l10n.apiErrorAuthInvalidSocialCredential,

      AppErrorCodeConstants.invalidRefreshToken =>
        l10n.apiErrorAuthSessionExpired,

      AppErrorCodeConstants.providerAlreadyLinked =>
        l10n.apiErrorAuthProviderAlreadyLinked,

      AppErrorCodeConstants.lastSignInMethod =>
        l10n.apiErrorAuthLastSignInMethod,

      // Payment
      AppErrorCodeConstants.storeClaimInvalid =>
        l10n.apiErrorPaymentInvalidReceipt,

      AppErrorCodeConstants.storeClaimOwnedByAnotherAccount =>
        l10n.apiErrorSubscriptionOwnedByAnotherAccount,

      AppErrorCodeConstants.storeClaimPending => l10n.apiErrorPaymentPending,

      AppErrorCodeConstants.productMismatch =>
        l10n.apiErrorPaymentProductMismatch,

      AppErrorCodeConstants.planNotFound => l10n.apiErrorPaymentPlanNotFound,

      AppErrorCodeConstants.paymentVerificationLimit =>
        l10n.apiErrorPaymentVerificationLimit,

      AppErrorCodeConstants.paymentGatewayUnavailable =>
        l10n.apiErrorPaymentGatewayUnavailable,

      AppErrorCodeConstants.invalidPaymentSignature =>
        l10n.apiErrorPaymentInvalid,

      AppErrorCodeConstants.subscriptionNotReady => l10n.apiErrorPaymentPending,

      AppErrorCodeConstants.entitlementTicketFailed =>
        l10n.apiErrorPaymentEntitlementFailed,

      AppErrorCodeConstants.subscriptionOwnedByAnotherAccount =>
        l10n.apiErrorSubscriptionOwnedByAnotherAccount,

      // Premium / quota
      AppErrorCodeConstants.affirmationRegenerationLimit =>
        l10n.apiErrorAffirmationLimit,

      AppErrorCodeConstants.premiumRequired => l10n.apiErrorPremiumRequired,

      AppErrorCodeConstants.quotaExceeded => l10n.apiErrorQuotaExceeded,

      AppErrorCodeConstants.storyQuotaExceeded =>
        l10n.apiErrorStoryQuotaExceeded,

      // Resource
      AppErrorCodeConstants.resourceNotFound => l10n.apiErrorResourceNotFound,

      AppErrorCodeConstants.invalidResourceState =>
        l10n.apiErrorInvalidResourceState,

      // Validation
      AppErrorCodeConstants.validationFailed => l10n.apiErrorValidation,

      AppErrorCodeConstants.tooManyGoals => l10n.apiErrorTooManyGoals,

      AppErrorCodeConstants.goalTooLong => l10n.apiErrorGoalTooLong,

      AppErrorCodeConstants.contentTooShort => l10n.apiErrorContentTooShort,

      // Infrastructure
      AppErrorCodeConstants.storageFailure => l10n.apiErrorStorage,

      AppErrorCodeConstants.aiUnavailable => l10n.apiErrorAiUnavailable,

      AppErrorCodeConstants.jobDispatchFailed => l10n.apiErrorJobDispatch,

      AppErrorCodeConstants.internalServerError => l10n.apiErrorServer,

      _ => null,
    };
  }

  String? _localizedJournalMessageForMeta(AppLocalizations l10n) {
    if (code != AppErrorCodeConstants.validationFailed) return null;

    return switch (meta['reason']) {
      'wrong_pin' => l10n.journalPinWrongError,
      'pin_mismatch' => l10n.journalPinMismatchError,
      _ => null,
    };
  }

  static ApiExceptionKind _kindForDio(
    DioException exception,
    int? status,
    String? code,
  ) {
    switch (exception.type) {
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

    if (exception.error is SocketException) {
      return ApiExceptionKind.network;
    }

    if (code == AppErrorCodeConstants.storeClaimInvalid &&
        status != AppStatusCodeConstants.badRequest) {
      return switch (status) {
        AppStatusCodeConstants.serviceUnavailable => ApiExceptionKind.server,
        _ => ApiExceptionKind.unknown,
      };
    }

    final backendKind = _kindForCode(code: code, statusCode: status);

    if (backendKind != null) {
      return backendKind;
    }

    return switch (status) {
      AppStatusCodeConstants.badRequest => ApiExceptionKind.badRequest,

      AppStatusCodeConstants.unauthorized => ApiExceptionKind.unauthorized,

      AppStatusCodeConstants.paymentRequired => ApiExceptionKind.rateLimited,

      AppStatusCodeConstants.forbidden => ApiExceptionKind.forbidden,

      AppStatusCodeConstants.notFound => ApiExceptionKind.notFound,

      AppStatusCodeConstants.conflict => ApiExceptionKind.conflict,

      AppStatusCodeConstants.unprocessableEntity => ApiExceptionKind.validation,

      AppStatusCodeConstants.locked => ApiExceptionKind.locked,

      AppStatusCodeConstants.tooManyRequests => ApiExceptionKind.rateLimited,

      final status? when AppStatusCodeConstants.isServerError(status) =>
        ApiExceptionKind.server,

      _ => ApiExceptionKind.unknown,
    };
  }

  static ApiExceptionKind? _kindForCode({
    required String? code,
    int? statusCode,
  }) {
    return switch (code) {
      // -------------------------------------------------------------------------
      // Authentication
      // -------------------------------------------------------------------------

      AppErrorCodeConstants.invalidSession => ApiExceptionKind.unauthorized,

      AppErrorCodeConstants.identityConflict => ApiExceptionKind.conflict,

      // AUTH-003 can currently return either 401 or 403, but semantically this
      // is access restriction rather than an expired authentication session.
      AppErrorCodeConstants.accessRestricted ||
      AppErrorCodeConstants.accessDenied => ApiExceptionKind.forbidden,

      // Unauthorized, NOT forbidden: isUnauthorized is what drives session
      // teardown and the bounce to sign-in. Mapping these to `forbidden` would
      // leave a revoked session sitting on screen looking authenticated.
      AppErrorCodeConstants.sessionRevoked ||
      AppErrorCodeConstants.refreshTokenReuse => ApiExceptionKind.unauthorized,

      // Conflicts, deliberately not unauthorized: the caller's own credential
      // is fine, the server state disagrees. Clearing their session would be
      // wrong.
      AppErrorCodeConstants.accountDeletionInProgress ||
      AppErrorCodeConstants.quotaIdentityConflict => ApiExceptionKind.conflict,

      // Both mean "the journal needs the PIN", never "this session is dead".
      // AUTH-013 arrives as a 401, so without this mapping it would fall
      // through to `unauthorized` and tear the session down over an idle tab.
      AppErrorCodeConstants.journalTemporarilyLocked ||
      AppErrorCodeConstants.journalUnlockRequired => ApiExceptionKind.locked,

      AppErrorCodeConstants.invalidSocialCredential =>
        ApiExceptionKind.unauthorized,

      AppErrorCodeConstants.invalidRefreshToken =>
        ApiExceptionKind.unauthorized,

      AppErrorCodeConstants.providerAlreadyLinked ||
      AppErrorCodeConstants.lastSignInMethod => ApiExceptionKind.conflict,

      // -------------------------------------------------------------------------
      // Payment
      // -------------------------------------------------------------------------
      AppErrorCodeConstants.storeClaimInvalid => ApiExceptionKind.badRequest,

      AppErrorCodeConstants.storeClaimOwnedByAnotherAccount ||
      AppErrorCodeConstants.storeClaimPending => ApiExceptionKind.conflict,

      AppErrorCodeConstants.productMismatch ||
      AppErrorCodeConstants.invalidPaymentSignature =>
        ApiExceptionKind.badRequest,

      AppErrorCodeConstants.planNotFound => ApiExceptionKind.notFound,

      AppErrorCodeConstants.paymentVerificationLimit =>
        ApiExceptionKind.rateLimited,

      AppErrorCodeConstants.paymentGatewayUnavailable ||
      AppErrorCodeConstants.subscriptionNotReady ||
      AppErrorCodeConstants.entitlementTicketFailed => ApiExceptionKind.server,

      AppErrorCodeConstants.subscriptionOwnedByAnotherAccount =>
        ApiExceptionKind.conflict,

      // -------------------------------------------------------------------------
      // Quota / premium
      // -------------------------------------------------------------------------
      AppErrorCodeConstants.affirmationRegenerationLimit ||
      AppErrorCodeConstants.quotaExceeded ||
      AppErrorCodeConstants.storyQuotaExceeded => ApiExceptionKind.rateLimited,

      AppErrorCodeConstants.premiumRequired => ApiExceptionKind.forbidden,

      // -------------------------------------------------------------------------
      // Resource
      // -------------------------------------------------------------------------
      AppErrorCodeConstants.resourceNotFound => ApiExceptionKind.notFound,

      AppErrorCodeConstants.invalidResourceState => ApiExceptionKind.conflict,

      // -------------------------------------------------------------------------
      // Validation
      // -------------------------------------------------------------------------
      AppErrorCodeConstants.validationFailed ||
      AppErrorCodeConstants.tooManyGoals ||
      AppErrorCodeConstants.goalTooLong ||
      AppErrorCodeConstants.contentTooShort => ApiExceptionKind.validation,

      // -------------------------------------------------------------------------
      // Server / infrastructure
      // -------------------------------------------------------------------------
      AppErrorCodeConstants.storageFailure ||
      AppErrorCodeConstants.aiUnavailable ||
      AppErrorCodeConstants.jobDispatchFailed ||
      AppErrorCodeConstants.internalServerError => ApiExceptionKind.server,

      _ => null,
    };
  }

  @override
  String toString() =>
      'ApiException(kind: $kind, code: $code, errorCode: $errorCode, '
      'message: $message)';
}

extension ApiExceptionExtension on ApiException? {
  String get displayErrorWithNull {
    if (this != null) return this!.displayError(l10n);
    return l10n.somethingWentWrong;
  }
}
