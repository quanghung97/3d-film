import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/user/apis/user_api.dart';
import 'package:lifelight/data/user/models/update_user_timezone_request.dart';
import 'package:lifelight/data/user/repositories/user_repository_iml.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';

void main() {
  for (final replacement in ['different account', 'same account relogin']) {
    test('does not retry an old timezone PATCH after $replacement', () async {
      final harness = _Harness();
      addTearDown(harness.close);
      final started = Completer<void>();
      final release = Completer<void>();
      var current = true;
      harness.adapter.respond = (options, call) async {
        if (call == 1) {
          started.complete();
          await release.future;
          return _response({'code': 'AUTH-009'}, 401);
        }
        return _snapshot();
      };

      final result = expectLater(
        harness.patch(() => current),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      await started.future;
      current = false;
      harness.store.replaceSession();
      release.complete();
      await result;

      expect(harness.adapter.requests, hasLength(1));
      expect(
        harness.adapter.requests.single.headers['Authorization'],
        'Bearer old-access',
      );
      expect(harness.refreshAdapter.requests, isEmpty);
      expect(harness.expiredCodes, isEmpty);
      expect(
        harness.store.values[TokenInterceptor.accessTokenKey],
        'replacement-access',
      );
      expect(
        harness.store.values[TokenInterceptor.refreshTokenKey],
        'replacement-refresh',
      );
    });
  }

  test(
    'same-session token rotation still retries the exact timezone PATCH',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      harness.adapter.respond = (_, call) {
        if (call == 1) {
          harness.store.replaceSession();
          return _response({'code': 'AUTH-009'}, 401);
        }
        return _snapshot();
      };

      final response = await harness.patch(() => true);

      expect(response.data?.timezone, 'Europe/Paris');
      expect(harness.adapter.requests, hasLength(2));
      expect(
        harness.adapter.requests.last.headers['Authorization'],
        'Bearer replacement-access',
      );
      expect(harness.adapter.requests.last.method, 'PATCH');
      expect(harness.adapter.requests.last.path, '/user/me');
      expect(harness.adapter.requests.last.data, {'timezone': 'Europe/Paris'});
      expect(harness.refreshAdapter.requests, isEmpty);
      expect(harness.expiredCodes, isEmpty);
    },
  );

  test(
    'checks ownership after the initial access-token read before dispatch',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      var current = true;
      harness.store.onAccessRead = () {
        current = false;
        harness.store.replaceSession();
      };

      await expectLater(
        harness.patch(() => current),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );

      expect(harness.adapter.requests, isEmpty);
      expect(harness.refreshAdapter.requests, isEmpty);
      expect(harness.expiredCodes, isEmpty);
      expect(
        harness.store.values[TokenInterceptor.accessTokenKey],
        'replacement-access',
      );
    },
  );

  test('checks ownership again after reading the retry token', () async {
    final harness = _Harness();
    addTearDown(harness.close);
    var current = true;
    harness.adapter.respond = (_, _) {
      harness.store.onAccessRead = () {
        current = false;
        harness.store.replaceSession();
      };
      return _response({'code': 'AUTH-009'}, 401);
    };

    await expectLater(
      harness.patch(() => current),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );

    expect(harness.adapter.requests, hasLength(1));
    expect(harness.refreshAdapter.requests, isEmpty);
    expect(harness.expiredCodes, isEmpty);
    expect(
      harness.store.values[TokenInterceptor.accessTokenKey],
      'replacement-access',
    );
  });

  test(
    'repository forwards the guard without adding it to the wire body',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      final repository = UserRepositoryImpl(
        UserApi(harness.dio),
        harness.store,
      );

      final user = await repository.updateTimezone(
        'Europe/Paris',
        isSessionCurrent: () => true,
      );
      expect(user.timezone, 'Europe/Paris');
      expect(harness.adapter.requests.single.data, {
        'timezone': 'Europe/Paris',
      });
      expect(
        harness.adapter.requests.single.extra[TokenInterceptor
            .requestCurrentKey],
        isA<bool Function()>(),
      );
      await expectLater(
        repository.updateTimezone(
          'Europe/Paris',
          isSessionCurrent: () => false,
        ),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            AppFailureReason.cancelled,
          ),
        ),
      );
      expect(harness.adapter.requests, hasLength(1));
    },
  );

  test(
    'stale refresh failure never signs out the replacement session',
    () async {
      final harness = _Harness();
      addTearDown(harness.close);
      var current = true;
      harness.adapter.respond = (_, _) => _response({'code': 'AUTH-001'}, 401);
      harness.refreshAdapter.respond = (_, _) {
        current = false;
        harness.store.replaceSession();
        return _response({'code': 'AUTH-009'}, 401);
      };

      await expectLater(
        harness.patch(() => current),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect(harness.adapter.requests, hasLength(1));
      expect(harness.refreshAdapter.requests, hasLength(1));
      expect(harness.expiredCodes, isEmpty);
      expect(
        harness.store.values[TokenInterceptor.accessTokenKey],
        'replacement-access',
      );
      expect(
        harness.store.values[TokenInterceptor.refreshTokenKey],
        'replacement-refresh',
      );
    },
  );

  for (final code in ['AUTH-001', 'AUTH-009', 'AUTH-010']) {
    test(
      'stale $code does not refresh or sign out the replacement session',
      () async {
        final harness = _Harness();
        addTearDown(harness.close);
        var current = true;
        harness.adapter.respond = (_, _) {
          current = false;
          harness.store.replaceSession();
          return _response({'code': code}, 401);
        };

        await expectLater(
          harness.patch(() => current),
          throwsA(
            isA<DioException>().having(
              (error) => error.type,
              'type',
              DioExceptionType.cancel,
            ),
          ),
        );

        expect(harness.adapter.requests, hasLength(1));
        expect(harness.refreshAdapter.requests, isEmpty);
        expect(harness.expiredCodes, isEmpty);
        expect(
          harness.store.values[TokenInterceptor.accessTokenKey],
          'replacement-access',
        );
        expect(
          harness.store.values[TokenInterceptor.refreshTokenKey],
          'replacement-refresh',
        );
      },
    );
  }
}

final class _Harness {
  _Harness() {
    dio.httpClientAdapter = adapter;
    refreshDio.httpClientAdapter = refreshAdapter;
    dio.interceptors.add(
      TokenInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        sessionTokens: LocalAuthSessionStore(store),
        onSessionExpired: expiredCodes.add,
      ),
    );
  }

  final store = _Store();
  final adapter = _Adapter();
  final refreshAdapter = _Adapter();
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'));
  final refreshDio = Dio(
    BaseOptions(baseUrl: 'https://api.example.test/api/v1'),
  );
  final expiredCodes = <String?>[];

  Future<ApiResponse<AuthUserResponse>> patch(
    bool Function() isSessionCurrent,
  ) => UserApi(dio).updateTimezone(
    const UpdateUserTimezoneRequest(timezone: 'Europe/Paris'),
    extras: {TokenInterceptor.requestCurrentKey: isSessionCurrent},
  );

  void close() {
    dio.close(force: true);
    refreshDio.close(force: true);
  }
}

final class _Store implements SecureStore {
  final values = {
    TokenInterceptor.accessTokenKey: 'old-access',
    TokenInterceptor.refreshTokenKey: 'old-refresh',
  };
  void Function()? onAccessRead;

  void replaceSession() {
    values[TokenInterceptor.accessTokenKey] = 'replacement-access';
    values[TokenInterceptor.refreshTokenKey] = 'replacement-refresh';
  }

  @override
  Future<String?> read(String key) async {
    if (key == TokenInterceptor.accessTokenKey) {
      final callback = onAccessRead;
      onAccessRead = null;
      callback?.call();
    }
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

final class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  FutureOr<ResponseBody> Function(RequestOptions, int) respond = (_, _) =>
      _snapshot();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return respond(options, requests.length);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _snapshot() => _response({
  'success': true,
  'message': 'Updated',
  'data': {
    'user_id': 'user-1',
    'is_new_user': false,
    'has_completed_onboarding': true,
    'language': 'en',
    'timezone': 'Europe/Paris',
  },
}, 200);

ResponseBody _response(Map<String, dynamic> body, int status) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
