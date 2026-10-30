import 'package:astara/data/user/models/update_user_language_request.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/core/network/token_interceptor.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/user/apis/user_api.dart';
import 'package:astara/data/user/models/update_user_timezone_request.dart';

void main() {
  for (final choice in AppLanguageChoice.values) {
    test(
      'PATCH language ${choice.code} uses the canonical envelope and current-request extras',
      () async {
        final adapter = _RecordingAdapter();
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'))
          ..httpClientAdapter = adapter;
        addTearDown(() => dio.close(force: true));
        bool current() => true;
        final response = await UserApi(dio).updateLanguage(
          UpdateUserLanguageRequest(language: choice),
          extras: {TokenInterceptor.requestCurrentKey: current},
        );
        expect(adapter.request?.method, 'PATCH');
        expect(adapter.request?.path, '/user/me/language');
        expect(
          adapter.request?.uri.toString(),
          'https://api.example.test/api/v1/user/me/language',
        );
        expect(adapter.request?.data, {'language': choice.code});
        expect(
          adapter.request?.extra[TokenInterceptor.requestCurrentKey],
          same(current),
        );
        expect(response.success, isTrue);
        expect(response.data?.userId, 'user-1');
        expect(response.data?.language, choice.code);
        expect(response.data?.birthTimezone, 'Asia/Ho_Chi_Minh');
      },
    );
  }

  test(
    'PATCHes the singular current-user route with a timezone-only body',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(() => dio.close(force: true));
      final api = UserApi(dio);

      final response = await api.updateTimezone(
        const UpdateUserTimezoneRequest(timezone: 'America/New_York'),
      );

      expect(adapter.request?.method, 'PATCH');
      expect(adapter.request?.path, '/user/me');
      expect(
        adapter.request?.uri.toString(),
        'https://api.example.test/api/v1/user/me',
      );
      expect(adapter.request?.queryParameters, isEmpty);
      expect(adapter.request?.data, {'timezone': 'America/New_York'});
      expect(response.success, isTrue);
      expect(response.message, 'Timezone updated');
      expect(response.data?.userId, 'user-1');
      expect(response.data?.timezone, 'America/New_York');
      expect(response.data?.birthTimezone, 'Asia/Ho_Chi_Minh');
    },
  );
}

final class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'message': 'Timezone updated',
        'data': {
          'user_id': 'user-1',
          'is_new_user': false,
          'has_completed_onboarding': false,
          'language': options.path.endsWith('/language')
              ? (options.data as Map)['language']
              : 'vi',
          'timezone': 'America/New_York',
          'birth_timezone': 'Asia/Ho_Chi_Minh',
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
