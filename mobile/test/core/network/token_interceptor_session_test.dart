import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

void main() {
  for (final code in ['AUTH-009', 'AUTH-010', 'AUTH-001']) {
    test(
      'old $code cannot replay a payload or expire the replacement',
      () async {
        final harness = _Harness();
        addTearDown(harness.close);
        await harness.signIn('B');
        final started = Completer<void>();
        final release = Completer<void>();
        harness.appAdapter.respond = (options) async {
          started.complete();
          await release.future;
          return _response({'code': code}, 401);
        };

        final pending = _outcome(
          harness.dio.post<dynamic>(
            '/conversations',
            data: {'message': 'private B payload'},
          ),
        );
        await started.future;
        await harness.replaceWith('A');
        release.complete();

        _expectCancelled(await pending);
        expect(harness.appAdapter.requests, hasLength(1));
        expect(harness.refreshAdapter.requests, isEmpty);
        expect(harness.expiredCodes, isEmpty);
        await harness.expectSession('A');
      },
    );
  }

  test(
    'replacement during the token read prevents the original request',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      await harness.signIn('B');
      final started = Completer<void>();
      final release = Completer<void>();
      harness.secureStore.beforeRead = (key) async {
        if (key == TokenInterceptor.accessTokenKey) {
          harness.secureStore.beforeRead = null;
          started.complete();
          await release.future;
        }
      };

      final pending = _outcome(
        harness.dio.post<dynamic>(
          '/conversations',
          data: {'message': 'private B payload'},
        ),
      );
      await started.future;
      final replacement = harness.replaceWith('A');
      release.complete();
      await replacement;

      _expectCancelled(await pending);
      expect(harness.appAdapter.requests, isEmpty);
      await harness.expectSession('A');
    },
  );

  test(
    'replacement wins while old forced logout deletion is pending',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      await harness.signIn('B');
      final started = Completer<void>();
      final release = Completer<void>();
      harness.secureStore.beforeDelete = (key) async {
        if (key == TokenInterceptor.accessTokenKey) {
          harness.secureStore.beforeDelete = null;
          started.complete();
          await release.future;
        }
      };
      harness.appAdapter.respond = (_) => _response({'code': 'AUTH-010'}, 401);

      final pending = _outcome(harness.dio.get<dynamic>('/private'));
      await started.future;
      final replacement = harness.replaceWith('A');
      release.complete();
      await replacement;

      _expectCancelled(await pending);
      await harness.expectSession('A');
      expect(harness.expiredCodes, isEmpty);
      harness.appAdapter.respond = (_) => _response({'ok': true}, 200);
      expect(
        await harness.dio.get<dynamic>('/current'),
        isA<Response<dynamic>>(),
      );
    },
  );

  test(
    'public response remains available across a session replacement',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      await harness.signIn('B');
      final started = Completer<void>();
      final release = Completer<void>();
      harness.appAdapter.respond = (options) async {
        expect(options.headers['Authorization'], isNull);
        started.complete();
        await release.future;
        return _response({'public': true}, 200);
      };

      final pending = harness.dio.get<dynamic>(
        '/public',
        options: Options(extra: {TokenInterceptor.skipAuthKey: true}),
      );
      await started.future;
      await harness.replaceWith('A');
      release.complete();

      expect((await pending).data, {'public': true});
      await harness.expectSession('A');
    },
  );

  test(
    'public unauthorized response cannot refresh or expire the session',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      await harness.signIn('A');
      harness.appAdapter.respond = (_) => _response({'code': 'AUTH-001'}, 401);

      final result = await _outcome(
        harness.dio.get<dynamic>(
          '/public',
          options: Options(extra: {TokenInterceptor.skipAuthKey: true}),
        ),
      );

      expect(
        result,
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status',
          401,
        ),
      );
      expect(harness.refreshAdapter.requests, isEmpty);
      expect(harness.expiredCodes, isEmpty);
      await harness.expectSession('A');
    },
  );

  test('old successful response is discarded after replacement', () async {
    final harness = _Harness();
    addTearDown(harness.close);
    await harness.signIn('B');
    final started = Completer<void>();
    final release = Completer<void>();
    harness.appAdapter.respond = (_) async {
      started.complete();
      await release.future;
      return _response({'private': 'B data'}, 200);
    };

    final pending = _outcome(harness.dio.get<dynamic>('/private'));
    await started.future;
    await harness.replaceWith('A');
    release.complete();

    _expectCancelled(await pending);
    await harness.expectSession('A');
  });

  for (final refreshSucceeds in [true, false]) {
    test(
      'old refresh ${refreshSucceeds ? 'success' : 'failure'} leaves the replacement intact',
      () async {
        final harness = _Harness();
        addTearDown(harness.close);
        await harness.signIn('B');
        final started = Completer<void>();
        final release = Completer<void>();
        harness.appAdapter.respond = (_) =>
            _response({'code': 'AUTH-001'}, 401);
        harness.refreshAdapter.respond = (_) async {
          started.complete();
          await release.future;
          return refreshSucceeds
              ? _response(_envelope('B'), 200)
              : _response({'code': 'AUTH-006'}, 401);
        };

        final pending = _outcome(harness.dio.get<dynamic>('/private'));
        await started.future;
        await harness.replaceWith('A');
        release.complete();

        _expectCancelled(await pending);
        await harness.expectSession('A');
        expect(harness.expiredCodes, isEmpty);
        expect(harness.appAdapter.requests, hasLength(1));
      },
    );
  }

  test(
    'replacement refresh runs independently and deduplicates its own requests',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      await harness.signIn('B');
      final oldStarted = Completer<void>();
      final releaseOld = Completer<void>();
      final currentStarted = Completer<void>();
      final releaseCurrent = Completer<void>();
      harness.appAdapter.respond = (options) =>
          options.headers['Authorization'] == 'Bearer A-rotated-access'
          ? _response({'ok': true}, 200)
          : _response({'code': 'AUTH-001'}, 401);
      harness.refreshAdapter.respond = (options) async {
        if ((options.data as Map)['refresh_token'] == 'B-refresh') {
          oldStarted.complete();
          await releaseOld.future;
          return _response(_envelope('B'), 200);
        }
        currentStarted.complete();
        await releaseCurrent.future;
        return _response(_envelope('A'), 200);
      };

      final old = _outcome(harness.dio.get<dynamic>('/old'));
      await oldStarted.future;
      await harness.replaceWith('A');
      final first = _outcome(harness.dio.get<dynamic>('/current-1'));
      final second = _outcome(harness.dio.get<dynamic>('/current-2'));
      await currentStarted.future.timeout(const Duration(seconds: 2));
      await Future<void>.delayed(Duration.zero);
      expect(harness.refreshAdapter.requests, hasLength(2));
      releaseOld.complete();
      _expectCancelled(await old);
      releaseCurrent.complete();

      expect(await first, isA<Response<dynamic>>());
      expect(await second, isA<Response<dynamic>>());
      expect(harness.refreshAdapter.requests, hasLength(2));
      await harness.expectSession('A', rotated: true);
      expect(harness.expiredCodes, isEmpty);
    },
  );

  test(
    'replacement wins when an old refresh secure write is already pending',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      await harness.signIn('B');
      final started = Completer<void>();
      final release = Completer<void>();
      harness.secureStore.beforeWrite = (key, value) async {
        if (value == 'B-rotated-access') {
          started.complete();
          await release.future;
        }
      };
      harness.appAdapter.respond = (_) => _response({'code': 'AUTH-001'}, 401);
      harness.refreshAdapter.respond = (_) => _response(_envelope('B'), 200);

      final pending = _outcome(harness.dio.get<dynamic>('/private'));
      await started.future;
      final replacement = harness.replaceWith('A');
      release.complete();
      await replacement;

      _expectCancelled(await pending);
      await harness.expectSession('A');
      expect(harness.expiredCodes, isEmpty);
    },
  );

  test(
    'old retried successful response is discarded after replacement',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      await harness.signIn('B');
      final retried = Completer<void>();
      final release = Completer<void>();
      harness.appAdapter.respond = (options) async {
        if (options.headers['Authorization'] == 'Bearer B-access') {
          return _response({'code': 'AUTH-001'}, 401);
        }
        retried.complete();
        await release.future;
        return _response({'private': 'B data'}, 200);
      };
      harness.refreshAdapter.respond = (_) => _response(_envelope('B'), 200);

      final pending = _outcome(harness.dio.get<dynamic>('/private'));
      await retried.future;
      await harness.replaceWith('A');
      release.complete();

      _expectCancelled(await pending);
      await harness.expectSession('A');
    },
  );
}

Future<Object> _outcome(Future<dynamic> request) => request.then<Object>(
  (dynamic value) => value as Object,
  onError: (Object error) => error,
);

void _expectCancelled(Object result) => expect(
  result,
  isA<DioException>().having(
    (error) => error.type,
    'type',
    DioExceptionType.cancel,
  ),
);

final class _Harness {
  _Harness() {
    dio.httpClientAdapter = appAdapter;
    refreshDio.httpClientAdapter = refreshAdapter;
    dio.interceptors.add(
      TokenInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        sessionTokens: localStore,
        onSessionExpired: expiredCodes.add,
      ),
    );
  }

  final secureStore = _Store();
  late final localStore = LocalAuthSessionStore(secureStore);
  final appAdapter = _Adapter();
  final refreshAdapter = _Adapter();
  final dio = Dio();
  final refreshDio = Dio();
  final expiredCodes = <String?>[];

  Future<void> signIn(String account) => localStore.save(
    accessToken: '$account-access',
    refreshToken: '$account-refresh',
    user: UserEntity(
      id: account,
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
    ),
  );

  Future<void> replaceWith(String account) async {
    await localStore.clear();
    await signIn(account);
  }

  Future<void> expectSession(String account, {bool rotated = false}) async {
    final session = await localStore.read();
    expect(session?.cachedUser.id, account);
    expect(session?.accessToken, '$account-${rotated ? 'rotated-' : ''}access');
    expect(
      session?.refreshToken,
      '$account-${rotated ? 'rotated-' : ''}refresh',
    );
  }

  void close() {
    dio.close(force: true);
    refreshDio.close(force: true);
  }
}

Map<String, dynamic> _envelope(String account) => {
  'success': true,
  'message': 'OK',
  'data': {
    'access_token': '$account-rotated-access',
    'refresh_token': '$account-rotated-refresh',
    'token_type': 'Bearer',
    'expires_in': 3600,
    'user': {
      'user_id': account,
      'is_new_user': false,
      'has_completed_onboarding': true,
      'language': 'en',
    },
    'entitlement': {
      'plan': 'free',
      'preferred_interpretation_style': 'beginner_friendly',
      'preferred_interpretation_length': 'brief',
      'aha_consumed': false,
    },
  },
};

ResponseBody _response(Object body, int status) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

final class _Adapter implements HttpClientAdapter {
  FutureOr<ResponseBody> Function(RequestOptions) respond = (_) =>
      _response({}, 200);
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

final class _Store implements SecureStore {
  final values = <String, String>{};
  Future<void> Function(String, String)? beforeWrite;
  Future<void> Function(String)? beforeRead;
  Future<void> Function(String)? beforeDelete;

  @override
  Future<String?> read(String key) async {
    await beforeRead?.call(key);
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    await beforeWrite?.call(key, value);
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    await beforeDelete?.call(key);
    values.remove(key);
  }
}
