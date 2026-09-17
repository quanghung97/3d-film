import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/constants/app_status_code_constants.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Adds the current access token to authenticated requests.
///
/// When an authenticated request returns 401:
/// 1. Bail out unless the business code means the session itself is dead —
///    see [AppErrorCodeConstants.requiresForceLogout].
/// 2. Try to refresh the session once.
/// 3. Persist the new tokens.
/// 4. Retry the failed request once.
/// 5. Force logout if refresh fails, clearing the tokens and surfacing a toast
///    that states why the user was signed out.
class TokenInterceptor extends Interceptor {
  TokenInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._store,
  });

  final Dio _dio;

  /// A Dio instance that does NOT contain this interceptor.
  ///
  /// This prevents `/auth/refresh` from recursively triggering refresh logic.
  final Dio _refreshDio;

  final SecureStore _store;

  static const String accessTokenKey = 'app.access_token';
  static const String refreshTokenKey = 'app.refresh_token';

  static const String _retryKey = 'token_refresh_retried';
  static const String _skipAuthKey = 'skip_auth';
  static const String _skipRefreshKey = 'skip_token_refresh';

  Completer<bool>? _refreshCompleter;

  /// True once this dead session has been signed out, so concurrent 401s do
  /// not stack duplicate toasts. Cleared as soon as a new token is presented.
  bool _loggingOut = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[_skipAuthKey] == true) {
      handler.next(options);
      return;
    }

    final token = await getAccessToken();

    if (token.isNotEmpty) {
      // A token is available again, so a later outage may announce its own
      // forced logout.
      _loggingOut = false;
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final request = err.requestOptions;

    if (statusCode != AppStatusCodeConstants.unauthorized) {
      handler.next(err);
      return;
    }

    // Public/auth endpoints should not trigger token refresh.
    if (request.extra[_skipRefreshKey] == true) {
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

    // Prevent retry loops.
    if (request.extra[_retryKey] == true) {
      await _forceLogout(errorCode);
      handler.next(err);
      return;
    }

    final refreshed = await _refreshAccessToken();

    if (!refreshed) {
      await _forceLogout(errorCode);
      handler.next(err);
      return;
    }

    try {
      final accessToken = await getAccessToken();

      final response = await _retryRequest(request, accessToken: accessToken);

      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode ==
          AppStatusCodeConstants.unauthorized) {
        await _forceLogout(_businessCodeOf(retryError.response?.data));
      }

      handler.next(retryError);
    } catch (_) {
      await _forceLogout(errorCode);
      handler.next(err);
    }
  }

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

  Future<bool> _refreshAccessToken() async {
    // Another request is already refreshing.
    final activeCompleter = _refreshCompleter;

    if (activeCompleter != null) {
      return activeCompleter.future;
    }

    final completer = Completer<bool>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await getRefreshToken();

      if (refreshToken.isEmpty) {
        completer.complete(false);
        return false;
      }

      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
        options: Options(
          extra: const {_skipAuthKey: true, _skipRefreshKey: true},
        ),
      );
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

      await _store.write(accessTokenKey, newAccessToken);

      // Support refresh-token rotation.
      if (newRefreshToken.isNotEmpty) {
        await _store.write(refreshTokenKey, newRefreshToken);
      }

      completer.complete(true);
      return true;
    } on DioException {
      completer.complete(false);
      return false;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _forceLogout(String? errorCode) async {
    await _store.delete(accessTokenKey);
    await _store.delete(refreshTokenKey);

    _announceForcedLogout(errorCode);
  }

  /// Signs out and explains why, exactly once per dead session.
  ///
  /// Kept synchronous so the navigator context is read and used without an
  /// intervening async gap.
  void _announceForcedLogout(String? errorCode) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    // Parallel requests can each surface a 401 for the same dead session; only
    // the first one gets to sign out and show the toast.
    if (_loggingOut) return;
    _loggingOut = true;

    final l10n = AppLocalizations.of(context);
    if (l10n != null) {
      AppToast.show(
        message: switch (errorCode) {
          AppErrorCodeConstants.invalidSession =>
            l10n.apiErrorAuthAccountUnavailable,
          _ => l10n.apiErrorAuthSessionExpired,
        },
        type: AppToastType.error,
      );
    }

    context.read<AuthBloc>().add(const AuthEvent.loggedOut());
  }

  Future<String> getAccessToken() async {
    return await _store.read(accessTokenKey) ?? '';
  }

  Future<String> getRefreshToken() async {
    return await _store.read(refreshTokenKey) ?? '';
  }
}
