import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';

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
        TokenInterceptor(
          dio: appDio,
          refreshDio: refreshDio,
          store: secureStore,
        ),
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
}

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

  final ResponseBody Function(RequestOptions options, int call) _respond;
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
