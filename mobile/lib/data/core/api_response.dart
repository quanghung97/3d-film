import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_response.freezed.dart';
part 'api_response.g.dart';

/// Shared response envelope every backend endpoint returns.
///
/// Mobile decides success/failure from [success] plus the transport-level
/// HTTP status — never from `data == null` or a status duplicated inside the
/// body. See skill `flutter-build-data-layer` (`api-response-schema.md`).
@Freezed(genericArgumentFactories: true)
abstract class ApiResponse<T> with _$ApiResponse<T> {
  const factory ApiResponse({
    required bool success,
    required String message,
    T? data,
    ApiPaginationMeta? meta,
    ApiError? error,
  }) = _ApiResponse<T>;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) => _$ApiResponseFromJson(json, fromJsonT);
}

/// Pagination metadata supporting both offset and cursor API responses.
@freezed
abstract class ApiPaginationMeta with _$ApiPaginationMeta {
  const factory ApiPaginationMeta({
    /// Maximum number of rows requested in either pagination mode.
    required int limit,

    /// Whether a later page exists.
    required bool hasNextPage,

    /// Whether an earlier page exists.
    required bool hasPrevPage,

    /// Offset page number; null for cursor pagination.
    int? page,

    /// Total count when the backend computes it; cursor mode may omit it.
    int? total,

    /// Offset page count; null for cursor pagination.
    int? totalPages,

    /// First cursor token; null for offset pagination or an empty page.
    String? startCursor,

    /// Last cursor token; null for offset pagination or an empty page.
    String? endCursor,
  }) = _ApiPaginationMeta;

  factory ApiPaginationMeta.fromJson(Map<String, dynamic> json) =>
      _$ApiPaginationMetaFromJson(json);
}

@freezed
abstract class ApiError with _$ApiError {
  const factory ApiError({
    required String code,

    /// Per-field validation messages, keyed by request field name.
    @Default(<String, List<String>>{}) Map<String, List<String>> fields,

    /// Machine-readable values the error code implies, e.g. AUTH-004 carries
    /// `lockedUntil` so the locked journal screen can count down without
    /// parsing the localized message. Empty when the backend sent no args.
    ///
    /// Kept separate from [fields], which is typed as lists of strings — the
    /// backend deliberately does not put scalars there (see
    /// `backend/src/common/filters/index.ts`).
    @Default(<String, dynamic>{}) Map<String, dynamic> meta,
  }) = _ApiError;

  factory ApiError.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorFromJson(json);
}
