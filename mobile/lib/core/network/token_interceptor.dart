import 'dart:async';

import 'package:dio/dio.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/constants/app_status_code_constants.dart';
import 'package:lifelight/core/storage/auth_session_tokens.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/data/core/api_response.dart';

/// Adds the current access token to authenticated requests.
///
/// When an authenticated request returns 401:
/// 1. Bail out unless the business code means the session itself is dead —
///    see [AppErrorCodeConstants.requiresForceLogout].
/// 2. For revocation/reuse, force logout immediately; otherwise refresh once.
/// 3. Persist the new tokens.
/// 4. Retry the failed request once.
/// 5. Only once refresh and retry have both failed, clear the tokens, cancel
///    what is still in flight, block further authenticated requests, and
///    announce the dead session through `onSessionExpired`.
///
/// Reporting the sign-out to the user is deliberately not this class's job:
/// it hands the backend's error code up and the app layer decides what to say.
class TokenInterceptor extends Interceptor {
  TokenInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._sessionTokens,
    required this._onSessionExpired,
  });

  final Dio _dio;

  /// A Dio instance that does NOT contain this interceptor.
  ///
  /// This prevents `/auth/refresh` from recursively triggering refresh logic.
  final Dio _refreshDio;

  final AuthSessionTokens _sessionTokens;

  /// Announces that the session is dead, once per dead session.
  ///
  /// A callback rather than an `AuthBloc` dependency: the bloc reaches this
  /// interceptor through its own repositories, so depending on it directly
  /// would close a cycle.
  final void Function(String? code) _onSessionExpired;

  static const String accessTokenKey = 'app.access_token';
  static const String refreshTokenKey = 'app.refresh_token';

  /// Marks a request that must bypass auth entirely — it neither carries a
  /// token nor is blocked once the session is dead.
  ///
  /// Sign-in MUST set this: it is the one call that has to survive a dead
  /// session, or the user can never get a new one.
  static const String skipAuthKey = 'skip_auth';

  /// Optional synchronous ownership check for a session-scoped request.
  static const String requestCurrentKey = 'request_session_current';

  static const String _retryKey = 'token_refresh_retried';
  static const String _skipRefreshKey = 'skip_token_refresh';

  static const String _requestRevisionKey = 'auth_session_revision';

  final _refreshCompleters = <int, Completer<bool>>{};
  int? _sessionCancelRevision;

  /// True once this session has been torn down, so concurrent 401s do not
  /// stack duplicate sign-outs and no further request is sent without a token.
  /// Cleared as soon as a new token is presented.
  bool _sessionDead = false;

  /// Cancels whatever is still in flight when the session dies. Replaced after
  /// each teardown so the next session starts with a live token.
  CancelToken _sessionCancelToken = CancelToken();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Checked before the dead-session gate: sign-in is the one call that has
    // to work while the session is dead, or the user can never replace it.
    if (options.extra[skipAuthKey] == true) {
      handler.next(options);
      return;
    }

    final revision = options.extra.putIfAbsent(
      _requestRevisionKey,
      () => _sessionTokens.sessionRevision,
    );
    final token = await getAccessToken();

    if (!_isRequestCurrent(options)) {
      handler.reject(_staleRequest(options));
      return;
    }

    if (token.isNotEmpty) {
      // A token is available again, so a later outage may announce its own
      // forced logout.
      _sessionDead = false;
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Everything queued behind a dead session would only earn another 401.
    if (_sessionDead) {
      handler.reject(
        DioException.requestCancelled(
          requestOptions: options,
          reason: 'Session expired',
          stackTrace: StackTrace.current,
        ),
      );
      return;
    }

    if (_sessionCancelRevision != revision) {
      _sessionCancelRevision = revision as int;
      _sessionCancelToken = CancelToken();
    }

    // Only when the caller has no token of its own — a caller managing its own
    // cancellation (the conversation stream) must keep controlling it.
    options.cancelToken ??= _sessionCancelToken;

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (!_isRequestCurrent(response.requestOptions)) {
      handler.reject(_staleRequest(response.requestOptions));
      return;
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final request = err.requestOptions;
    final revision = request.extra[_requestRevisionKey] as int?;

    if (!_isRequestCurrent(request)) {
      handler.next(_staleRequest(request));
      return;
    }

    if (statusCode != AppStatusCodeConstants.unauthorized) {
      handler.next(err);
      return;
    }

    // Public/auth endpoints should not trigger token refresh.
    if (request.extra[skipAuthKey] == true ||
        request.extra[_skipRefreshKey] == true) {
      handler.next(err);
      return;
    }

    // A 401 that only reports a restriction or a generic server fault leaves
    // the session intact — refreshing or signing out would be wrong.
    final errorCode = _businessCodeOf(err.response?.data);
    if (!AppErrorCodeConstants.requiresForceLogout(errorCode)) {
      handler.next(err);
      return;
    }

    // A refresh rotates the server session, so a request still in flight with
    // its old access token can receive AUTH-009 after a new token was stored.
    // Retry that request once with the current token instead of evicting the
    // freshly refreshed session. AUTH-010 (refresh reuse) is always terminal.
    if (errorCode == AppErrorCodeConstants.sessionRevoked) {
      final currentToken = await getAccessToken();
      if (!_isRequestCurrent(request)) {
        handler.next(_staleRequest(request));
        return;
      }
      final sentToken = request.headers['Authorization'];
      if (request.extra[_retryKey] != true &&
          currentToken.isNotEmpty &&
          sentToken is String &&
          sentToken.startsWith('Bearer ') &&
          sentToken != 'Bearer $currentToken') {
        try {
          final response = await _retryRequest(
            request,
            accessToken: currentToken,
          );
          if (!_isRequestCurrent(request)) {
            handler.next(_staleRequest(request));
            return;
          }
          handler.resolve(response);
        } on DioException catch (retryError) {
          handler.next(retryError);
        }
        return;
      }
    }
    if (errorCode == AppErrorCodeConstants.sessionRevoked ||
        errorCode == AppErrorCodeConstants.refreshTokenReuse) {
      await _forceLogout(errorCode, revision: revision);
      handler.next(_isRequestCurrent(request) ? err : _staleRequest(request));
      return;
    }

    // Prevent retry loops.
    if (request.extra[_retryKey] == true) {
      await _forceLogout(errorCode, revision: revision);
      handler.next(_isRequestCurrent(request) ? err : _staleRequest(request));
      return;
    }

    final refreshed = await _refreshAccessToken(revision!);

    if (!_isRequestCurrent(request)) {
      handler.next(_staleRequest(request));
      return;
    }

    if (!refreshed) {
      await _forceLogout(errorCode, revision: revision);
      handler.next(_isRequestCurrent(request) ? err : _staleRequest(request));
      return;
    }

    try {
      final accessToken = await getAccessToken();

      if (!_isRequestCurrent(request)) {
        handler.next(_staleRequest(request));
        return;
      }

      final response = await _retryRequest(request, accessToken: accessToken);
      if (!_isRequestCurrent(request)) {
        handler.next(_staleRequest(request));
        return;
      }
      handler.resolve(response);
    } on DioException catch (retryError) {
      if (!_isRequestCurrent(request)) {
        handler.next(_staleRequest(request));
        return;
      }
      if (retryError.response?.statusCode ==
          AppStatusCodeConstants.unauthorized) {
        await _forceLogout(
          _businessCodeOf(retryError.response?.data),
          revision: revision,
        );
      }

      handler.next(retryError);
    } catch (_) {
      if (!_isRequestCurrent(request)) {
        handler.next(_staleRequest(request));
        return;
      }
      await _forceLogout(errorCode, revision: revision);
      handler.next(_isRequestCurrent(request) ? err : _staleRequest(request));
    }
  }

  bool _isRequestCurrent(RequestOptions request) {
    if (request.extra[skipAuthKey] == true) return true;
    final revision = request.extra[_requestRevisionKey] as int?;
    if (revision != null && revision != _sessionTokens.sessionRevision) {
      return false;
    }
    final isCurrent = request.extra[requestCurrentKey] as bool Function()?;
    return isCurrent?.call() ?? true;
  }

  static DioException _staleRequest(RequestOptions request) =>
      DioException.requestCancelled(
        requestOptions: request,
        reason: 'Request session replaced',
        stackTrace: StackTrace.current,
      );

  /// Reads the backend business code out of an error envelope, if present.
  ///
  /// Mirrors `ApiException`'s precedence: a top-level `code` wins over a
  /// `code` nested under `error`.
  static String? _businessCodeOf(Object? body) {
    if (body is! Map<String, dynamic>) return null;

    final nested = body['error'];
    final raw =
        body['code'] ??
        (nested is Map<String, dynamic> ? nested['code'] : null);

    if (raw is! String) return null;
    final normalized = raw.trim();

    return normalized.isEmpty ? null : normalized;
  }

  Future<Response<dynamic>> _retryRequest(
    RequestOptions request, {
    required String accessToken,
  }) {
    if (!_isRequestCurrent(request)) {
      return Future.error(_staleRequest(request));
    }
    final headers = Map<String, dynamic>.from(request.headers);

    if (accessToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $accessToken';
    }

    return _dio.request<dynamic>(
      request.path,
      data: request.data,
      queryParameters: request.queryParameters,
      options: Options(
        method: request.method,
        headers: headers,
        responseType: request.responseType,
        contentType: request.contentType,
        followRedirects: request.followRedirects,
        receiveDataWhenStatusError: request.receiveDataWhenStatusError,
        sendTimeout: request.sendTimeout,
        receiveTimeout: request.receiveTimeout,
        extra: {...request.extra, _retryKey: true},
      ),
      cancelToken: request.cancelToken,
      onSendProgress: request.onSendProgress,
      onReceiveProgress: request.onReceiveProgress,
    );
  }

  Future<bool> _refreshAccessToken(int revision) async {
    // Another request is already refreshing.
    final activeCompleter = _refreshCompleters[revision];

    if (activeCompleter != null) {
      return activeCompleter.future;
    }

    final completer = Completer<bool>();
    _refreshCompleters[revision] = completer;

    try {
      final refreshToken = await getRefreshToken();

      if (revision != _sessionTokens.sessionRevision || refreshToken.isEmpty) {
        completer.complete(false);
        return false;
      }

      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
        options: Options(
          extra: const {skipAuthKey: true, _skipRefreshKey: true},
        ),
      );
      if (revision != _sessionTokens.sessionRevision) {
        completer.complete(false);
        return false;
      }
      final body = response.data;
      if (body == null) {
        completer.complete(false);
        return false;
      }

      final envelope = ApiResponse<AuthSessionResponse>.fromJson(
        body,
        (json) => AuthSessionResponse.fromJson(json as Map<String, dynamic>),
      );
      final session = envelope.success ? envelope.data : null;
      if (session == null) {
        completer.complete(false);
        return false;
      }

      final newAccessToken = session.accessToken;
      final newRefreshToken = session.refreshToken;

      if (newAccessToken.isEmpty) {
        completer.complete(false);
        return false;
      }

      final stored = await _sessionTokens.rotateTokens(
        expectedRevision: revision,
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );
      completer.complete(stored);
      return stored;
    } on DioException {
      completer.complete(false);
      return false;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshCompleters.remove(revision);
    }
  }

  /// Tears the dead session down, exactly once, after refresh and retry have
  /// both failed.
  ///
  /// Parallel requests can each surface a 401 for the same dead session, so
  /// everything past the guard runs for the first one only.
  Future<void> _forceLogout(String? errorCode, {required int? revision}) async {
    if (revision == null || revision != _sessionTokens.sessionRevision) return;
    if (_sessionDead) return;
    _sessionDead = true;

    final cleared = await _sessionTokens.clearTokens(
      expectedRevision: revision,
    );
    if (!cleared || revision != _sessionTokens.sessionRevision) return;

    // Only the failed generation may cancel its requests or announce expiry.
    final cancelledSession = _sessionCancelToken;
    _sessionCancelToken = CancelToken();
    cancelledSession.cancel('Session expired');

    _onSessionExpired(errorCode);
  }

  Future<String> getAccessToken() => _sessionTokens.readAccessToken();

  Future<String> getRefreshToken() => _sessionTokens.readRefreshToken();
}
