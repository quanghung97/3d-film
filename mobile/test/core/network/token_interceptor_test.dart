import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';

void main() {
  test(
    'unwraps the refresh ApiResponse, rotates tokens, and retries once',
    () async {
      final secureStore = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final appAdapter = _Adapter((_, call) {
        return call == 1
            ? _jsonResponse({'error': 'expired', 'code': 'AUTH-001'}, 401)
            : _jsonResponse({'ok': true}, 200);
      });
      final refreshAdapter = _Adapter((options, _) {
        expect(options.path, '/auth/refresh');
        return _jsonResponse(_refreshEnvelope(), 200);
      });
      final appDio = Dio()..httpClientAdapter = appAdapter;
      final refreshDio = Dio()..httpClientAdapter = refreshAdapter;
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: secureStore),
      );

      final response = await appDio.get<Map<String, dynamic>>('/protected');

      expect(response.data, {'ok': true});
      expect(appAdapter.calls, 2);
      expect(refreshAdapter.calls, 1);
      expect(secureStore.values[TokenInterceptor.accessTokenKey], 'new-access');
      expect(
        secureStore.values[TokenInterceptor.refreshTokenKey],
        'new-refresh',
      );
    },
  );

  group('force-logout gating', () {
    test(
      'an in-flight AUTH-009 from before refresh retries with the new token',
      () async {
        final staleRequestStarted = Completer<void>();
        final releaseStaleResponse = Completer<void>();
        final expiredCodes = <String?>[];
        final store = _MemorySecureStore({
          TokenInterceptor.accessTokenKey: 'old-access',
          TokenInterceptor.refreshTokenKey: 'old-refresh',
        });
        final appAdapter = _Adapter((options, _) async {
          if (options.path == '/slow' &&
              options.headers['Authorization'] == 'Bearer old-access') {
            staleRequestStarted.complete();
            await releaseStaleResponse.future;
            return _jsonResponse({'code': 'AUTH-009'}, 401);
          }
          if (options.headers['Authorization'] == 'Bearer old-access') {
            return _jsonResponse({'code': 'AUTH-001'}, 401);
          }
          return _jsonResponse({'ok': true}, 200);
        });
        final refreshAdapter = _Adapter(
          (_, _) => _jsonResponse(_refreshEnvelope(), 200),
        );
        final appDio = Dio()..httpClientAdapter = appAdapter;
        final refreshDio = Dio()..httpClientAdapter = refreshAdapter;
        appDio.interceptors.add(
          _interceptor(
            dio: appDio,
            refreshDio: refreshDio,
            store: store,
            expiredCodes: expiredCodes,
          ),
        );

        final slow = appDio.get<Map<String, dynamic>>('/slow');
        await staleRequestStarted.future;
        final rotated = await appDio.get<Map<String, dynamic>>('/rotate');
        expect(rotated.data, {'ok': true});
        releaseStaleResponse.complete();
        final response = await slow;

        expect(response.data, {'ok': true});
        expect(refreshAdapter.calls, 1);
        expect(expiredCodes, isEmpty);
        expect(store.values[TokenInterceptor.accessTokenKey], 'new-access');
        expect(store.values[TokenInterceptor.refreshTokenKey], 'new-refresh');
      },
    );

    test(
      'AUTH-010 remains terminal even after the access token changes',
      () async {
        final expiredCodes = <String?>[];
        final store = _MemorySecureStore({
          TokenInterceptor.accessTokenKey: 'old-access',
          TokenInterceptor.refreshTokenKey: 'old-refresh',
        });
        final refreshAdapter = _Adapter(
          (_, _) => _jsonResponse(_refreshEnvelope(), 200),
        );
        final appDio = Dio()
          ..httpClientAdapter = _Adapter((options, _) {
            store.values[TokenInterceptor.accessTokenKey] = 'new-access';
            return _jsonResponse({'code': 'AUTH-010'}, 401);
          });
        final refreshDio = Dio()..httpClientAdapter = refreshAdapter;
        appDio.interceptors.add(
          _interceptor(
            dio: appDio,
            refreshDio: refreshDio,
            store: store,
            expiredCodes: expiredCodes,
          ),
        );

        await expectLater(
          appDio.get<dynamic>('/protected'),
          throwsA(isA<DioException>()),
        );

        expect(refreshAdapter.calls, 0);
        expect(expiredCodes, ['AUTH-010']);
        expect(store.values[TokenInterceptor.accessTokenKey], isNull);
        expect(store.values[TokenInterceptor.refreshTokenKey], isNull);
      },
    );
    for (final code in [
      AppErrorCodeConstants.sessionRevoked,
      AppErrorCodeConstants.refreshTokenReuse,
    ]) {
      test(
        '$code immediately revokes the session without refreshing',
        () async {
          final expiredCodes = <String?>[];
          final store = _MemorySecureStore({
            TokenInterceptor.accessTokenKey: 'old-access',
            TokenInterceptor.refreshTokenKey: 'old-refresh',
            'app.installation_id': 'persistent-installation',
          });
          final refreshAdapter = _Adapter(
            (_, _) => _jsonResponse(_refreshEnvelope(), 200),
          );
          final appDio = Dio()
            ..httpClientAdapter = _Adapter(
              (_, _) => _jsonResponse({'error': 'revoked', 'code': code}, 401),
            );
          final refreshDio = Dio()..httpClientAdapter = refreshAdapter;
          appDio.interceptors.add(
            _interceptor(
              dio: appDio,
              refreshDio: refreshDio,
              store: store,
              expiredCodes: expiredCodes,
            ),
          );

          await expectLater(
            appDio.get<dynamic>('/protected'),
            throwsA(isA<DioException>()),
          );

          expect(refreshAdapter.calls, 0);
          expect(expiredCodes, [code]);
          expect(store.values[TokenInterceptor.accessTokenKey], isNull);
          expect(store.values[TokenInterceptor.refreshTokenKey], isNull);
          expect(
            store.values['app.installation_id'],
            'persistent-installation',
          );
        },
      );
    }

    test(
      'AUTH-013 keeps the session without refreshing or signing out',
      () async {
        final expiredCodes = <String?>[];
        final store = _MemorySecureStore({
          TokenInterceptor.accessTokenKey: 'old-access',
          TokenInterceptor.refreshTokenKey: 'old-refresh',
        });
        final refreshAdapter = _Adapter(
          (_, _) => _jsonResponse(_refreshEnvelope(), 200),
        );
        final appDio = Dio()
          ..httpClientAdapter = _Adapter(
            (_, _) => _jsonResponse({
              'error': {'code': AppErrorCodeConstants.journalUnlockRequired},
            }, 401),
          );
        final refreshDio = Dio()..httpClientAdapter = refreshAdapter;
        appDio.interceptors.add(
          _interceptor(
            dio: appDio,
            refreshDio: refreshDio,
            store: store,
            expiredCodes: expiredCodes,
          ),
        );

        await expectLater(
          appDio.get<dynamic>('/journal'),
          throwsA(isA<DioException>()),
        );

        expect(refreshAdapter.calls, 0);
        expect(expiredCodes, isEmpty);
        expect(store.values[TokenInterceptor.accessTokenKey], 'old-access');
        expect(store.values[TokenInterceptor.refreshTokenKey], 'old-refresh');
      },
    );
    test(
      'clears tokens when refresh fails on a 401 without a business code',
      () async {
        final secureStore = _MemorySecureStore({
          TokenInterceptor.accessTokenKey: 'old-access',
          TokenInterceptor.refreshTokenKey: 'old-refresh',
        });
        final appDio = Dio()
          ..httpClientAdapter = _Adapter(
            (_, _) => _jsonResponse({'message': 'nope'}, 401),
          );
        final refreshDio = Dio()
          ..httpClientAdapter = _Adapter(
            (_, _) => _jsonResponse({'message': 'nope'}, 401),
          );
        appDio.interceptors.add(
          _interceptor(dio: appDio, refreshDio: refreshDio, store: secureStore),
        );

        await expectLater(
          appDio.get<Map<String, dynamic>>('/protected'),
          throwsA(isA<DioException>()),
        );

        expect(secureStore.values, isEmpty);
      },
    );

    test('keeps the session for a 401 carrying AUTH-003', () async {
      final secureStore = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final refreshAdapter = _Adapter(
        (_, _) => _jsonResponse({'message': 'nope'}, 401),
      );
      final appDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) => _jsonResponse({'error': 'locked', 'code': 'AUTH-003'}, 401),
        );
      final refreshDio = Dio()..httpClientAdapter = refreshAdapter;
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: secureStore),
      );

      await expectLater(
        appDio.get<Map<String, dynamic>>('/protected'),
        throwsA(isA<DioException>()),
      );

      expect(
        refreshAdapter.calls,
        0,
        reason: 'AUTH-003 must not spend a refresh',
      );
      expect(secureStore.values[TokenInterceptor.accessTokenKey], 'old-access');
      expect(
        secureStore.values[TokenInterceptor.refreshTokenKey],
        'old-refresh',
      );
    });

    test('keeps the session for a 401 carrying SRV-001', () async {
      final secureStore = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final appDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) => _jsonResponse({'error': 'boom', 'code': 'SRV-001'}, 401),
        );
      final refreshDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) => _jsonResponse({'message': 'nope'}, 401),
        );
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: secureStore),
      );

      await expectLater(
        appDio.get<Map<String, dynamic>>('/protected'),
        throwsA(isA<DioException>()),
      );

      expect(secureStore.values[TokenInterceptor.accessTokenKey], 'old-access');
    });

    test('clears tokens when AUTH-006 survives a failed refresh', () async {
      final secureStore = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final appDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      final refreshDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: secureStore),
      );

      await expectLater(
        appDio.get<Map<String, dynamic>>('/protected'),
        throwsA(isA<DioException>()),
      );

      expect(secureStore.values, isEmpty);
    });
  });

  group('AppErrorCodeConstants.requiresForceLogout', () {
    test('accepts only the session-invalidating auth codes', () {
      expect(AppErrorCodeConstants.requiresForceLogout(null), isTrue);
      expect(
        AppErrorCodeConstants.requiresForceLogout(
          AppErrorCodeConstants.invalidSession,
        ),
        isTrue,
      );
      expect(
        AppErrorCodeConstants.requiresForceLogout(
          AppErrorCodeConstants.invalidRefreshToken,
        ),
        isTrue,
      );
    });

    test('rejects codes that only restrict access or report server faults', () {
      expect(
        AppErrorCodeConstants.requiresForceLogout(
          AppErrorCodeConstants.accessRestricted,
        ),
        isFalse,
      );
      expect(
        AppErrorCodeConstants.requiresForceLogout(
          AppErrorCodeConstants.internalServerError,
        ),
        isFalse,
      );
      expect(
        AppErrorCodeConstants.requiresForceLogout(
          AppErrorCodeConstants.accessDenied,
        ),
        isFalse,
      );
    });
  });

  group('dead session', () {
    test('announces the backend code once for parallel 401s', () async {
      final expiredCodes = <String?>[];
      final store = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final appDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      final refreshDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      appDio.interceptors.add(
        _interceptor(
          dio: appDio,
          refreshDio: refreshDio,
          store: store,
          expiredCodes: expiredCodes,
        ),
      );

      await Future.wait([
        _swallow(appDio.get<dynamic>('/a')),
        _swallow(appDio.get<dynamic>('/b')),
        _swallow(appDio.get<dynamic>('/c')),
      ]);

      expect(expiredCodes, [
        'AUTH-006',
      ], reason: 'one dead session must announce exactly once');
    });

    test('cancels a request already in flight when the session dies', () async {
      final store = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      // The slow request is still open when the fast one kills the session.
      final slowRequest = Completer<void>();
      final appDio = Dio()
        ..httpClientAdapter = _Adapter((options, _) async {
          if (options.path == '/slow') await slowRequest.future;
          return _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401);
        });
      final refreshDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: store),
      );

      final slow = appDio.get<dynamic>('/slow');
      await _swallow(appDio.get<dynamic>('/fast'));

      await expectLater(
        slow,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      slowRequest.complete();
    });

    test('rejects a later request without sending it', () async {
      final store = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final appAdapter = _Adapter(
        (_, _) => _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
      );
      final appDio = Dio()..httpClientAdapter = appAdapter;
      final refreshDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: store),
      );

      await _swallow(appDio.get<dynamic>('/protected'));
      final callsAfterLogout = appAdapter.calls;

      await expectLater(
        appDio.get<dynamic>('/again'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect(
        appAdapter.calls,
        callsAfterLogout,
        reason: 'a dead session must not reach the network again',
      );
    });

    test('still lets sign-in through, so the user can recover', () async {
      final store = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final appAdapter = _Adapter(
        (options, _) => options.path == '/auth/social'
            ? _jsonResponse({'ok': true}, 200)
            : _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
      );
      final appDio = Dio()..httpClientAdapter = appAdapter;
      final refreshDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: store),
      );

      await _swallow(appDio.get<dynamic>('/protected'));

      final response = await appDio.post<Map<String, dynamic>>(
        '/auth/social',
        options: Options(extra: const {TokenInterceptor.skipAuthKey: true}),
      );

      expect(response.data, {
        'ok': true,
      }, reason: 'blocking sign-in would strand the user permanently');
    });

    test('reopens the gate once a new token is stored', () async {
      final store = _MemorySecureStore({
        TokenInterceptor.accessTokenKey: 'old-access',
        TokenInterceptor.refreshTokenKey: 'old-refresh',
      });
      final appAdapter = _Adapter(
        (options, _) => options.headers['Authorization'] == 'Bearer fresh'
            ? _jsonResponse({'ok': true}, 200)
            : _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
      );
      final appDio = Dio()..httpClientAdapter = appAdapter;
      final refreshDio = Dio()
        ..httpClientAdapter = _Adapter(
          (_, _) =>
              _jsonResponse({'error': 'expired', 'code': 'AUTH-006'}, 401),
        );
      appDio.interceptors.add(
        _interceptor(dio: appDio, refreshDio: refreshDio, store: store),
      );

      await _swallow(appDio.get<dynamic>('/protected'));
      // Signing in again writes a fresh pair through LocalAuthSessionStore.
      store.values[TokenInterceptor.accessTokenKey] = 'fresh';
      store.values[TokenInterceptor.refreshTokenKey] = 'fresh-refresh';

      final response = await appDio.get<Map<String, dynamic>>('/protected');

      expect(response.data, {'ok': true});
    });
  });
}

Future<void> _swallow(Future<void> request) async {
  try {
    await request;
  } on DioException {
    // The failure itself is what arms the behavior under test.
  }
}

/// Builds the interceptor under test, recording what it announced.
///
/// [expiredCodes] receives one entry per announced dead session, so a test can
/// assert both the reported code and that N parallel 401s announce only once.
TokenInterceptor _interceptor({
  required Dio dio,
  required Dio refreshDio,
  required SecureStore store,
  List<String?>? expiredCodes,
}) => TokenInterceptor(
  dio: dio,
  refreshDio: refreshDio,
  sessionTokens: LocalAuthSessionStore(store),
  onSessionExpired: (code) => expiredCodes?.add(code),
);

Map<String, dynamic> _refreshEnvelope() => {
  'success': true,
  'message': 'OK',
  'data': {
    'access_token': 'new-access',
    'refresh_token': 'new-refresh',
    'token_type': 'Bearer',
    'expires_in': 3600,
    'user': {
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': true,
      'language': 'en',
      'name': null,
      'avatar_url': null,
      'access_mode': null,
    },
    'entitlement': {
      'plan': 'free',
      'preferred_interpretation_style': 'beginner_friendly',
      'preferred_interpretation_length': 'brief',
      'aha_consumed': false,
    },
  },
};

ResponseBody _jsonResponse(Object body, int statusCode) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

final class _Adapter implements HttpClientAdapter {
  _Adapter(this._respond);

  final FutureOr<ResponseBody> Function(RequestOptions options, int call)
  _respond;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _respond(options, ++calls);

  @override
  void close({bool force = false}) {}
}

final class _MemorySecureStore implements SecureStore {
  _MemorySecureStore(this.values);

  final Map<String, String> values;

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
