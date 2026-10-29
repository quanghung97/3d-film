import 'package:astara/data/user/models/update_user_language_request.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/core/network/token_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/models/responses/auth_user_response.dart';
import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/user/apis/user_api.dart';
import 'package:astara/data/user/models/update_user_timezone_request.dart';
import 'package:astara/data/user/repositories/user_repository_iml.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/user/i_user_repository.dart';

void main() {
  late _RecordingUserApi api;
  late _RecordingStore store;
  late IUserRepository repository;

  setUp(() {
    api = _RecordingUserApi();
    store = _RecordingStore();
    repository = UserRepositoryImpl(api, store);
  });

  for (final choice in AppLanguageChoice.values) {
    test(
      'updates ${choice.code} without replacing session/cache fields',
      () async {
        api.response = api.response.copyWith(
          data: api.response.data!.copyWith(language: choice.code),
        );
        bool current() => true;
        final user = await repository.updateLanguage(
          choice,
          isSessionCurrent: current,
        );
        expect(api.languageRequest?.toJson(), {'language': choice.code});
        expect(
          api.languageExtras?[TokenInterceptor.requestCurrentKey],
          same(current),
        );
        expect(user.language, choice.code);
        expect(user.id, 'user-1');
        expect(user.birthTimezone, 'Asia/Ho_Chi_Minh');
        expect(api.fetchCalls, 0);
        expect(store.operations, isEmpty);
      },
    );
  }
  test(
    'language failures preserve typed failures and reject missing/failed envelopes',
    () async {
      const failure = AppFailure(AppFailureReason.network);
      api.error = failure;
      await expectLater(
        repository.updateLanguage(AppLanguageChoice.fr),
        throwsA(same(failure)),
      );
      api.error = null;
      api.response = api.response.copyWith(success: false);
      await expectLater(
        repository.updateLanguage(AppLanguageChoice.fr),
        throwsA(isA<AppFailure>()),
      );
      api.response = api.response.copyWith(success: true, data: null);
      await expectLater(
        repository.updateLanguage(AppLanguageChoice.fr),
        throwsA(isA<AppFailure>()),
      );
      expect(store.operations, isEmpty);
    },
  );
  test(
    'language network/404 errors use the existing typed failure boundary',
    () async {
      for (final status in [null, 404]) {
        final request = RequestOptions(path: '/user/me/language');
        api.error = DioException(
          requestOptions: request,
          type: status == null
              ? DioExceptionType.connectionError
              : DioExceptionType.badResponse,
          response: status == null
              ? null
              : Response<dynamic>(requestOptions: request, statusCode: status),
        );
        await expectLater(
          repository.updateLanguage(AppLanguageChoice.fr),
          throwsA(isA<AppFailure>()),
        );
      }
    },
  );

  test(
    'updates timezone and maps the canonical snapshot without cache writes',
    () async {
      final user = await repository.updateTimezone('America/New_York');

      expect(api.request?.toJson(), {'timezone': 'America/New_York'});
      expect(api.updateCalls, 1);
      expect(api.fetchCalls, 0);
      expect(user.id, 'user-1');
      expect(user.timezone, 'America/New_York');
      expect(user.birthTimezone, 'Asia/Ho_Chi_Minh');
      expect(user.hasCompletedOnboarding, isFalse);
      expect(store.operations, isEmpty);
    },
  );

  test('rejects an unsuccessful envelope even when it carries data', () async {
    api.response = api.response.copyWith(
      success: false,
      error: const ApiError(code: 'VALIDATION-001'),
    );

    await expectLater(
      repository.updateTimezone('America/New_York'),
      throwsA(isA<AppFailure>()),
    );
    expect(store.operations, isEmpty);
  });

  test('rejects a successful envelope without its canonical user', () async {
    api.response = api.response.copyWith(data: null);

    await expectLater(
      repository.updateTimezone('America/New_York'),
      throwsA(isA<AppFailure>()),
    );
    expect(store.operations, isEmpty);
  });

  test(
    'translates network failures at the existing repository boundary',
    () async {
      api.error = DioException(
        requestOptions: RequestOptions(path: '/user/me'),
        type: DioExceptionType.connectionError,
      );

      await expectLater(
        repository.updateTimezone('America/New_York'),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            AppFailureReason.network,
          ),
        ),
      );
      expect(store.operations, isEmpty);
    },
  );
}

final class _RecordingUserApi implements UserApi {
  UpdateUserLanguageRequest? languageRequest;
  Map<String, dynamic>? languageExtras;
  @override
  Future<ApiResponse<AuthUserResponse>> updateLanguage(
    UpdateUserLanguageRequest request, {
    Map<String, dynamic>? extras,
  }) async {
    languageRequest = request;
    languageExtras = extras;
    if (error != null) throw error!;
    return response;
  }

  UpdateUserTimezoneRequest? request;
  int updateCalls = 0;
  int fetchCalls = 0;
  Object? error;
  ApiResponse<AuthUserResponse> response = ApiResponse(
    success: true,
    message: 'Timezone updated',
    data: AuthUserResponse.fromJson({
      'user_id': 'user-1',
      'is_new_user': false,
      'has_completed_onboarding': false,
      'language': 'vi',
      'timezone': 'America/New_York',
      'birth_timezone': 'Asia/Ho_Chi_Minh',
    }),
  );

  @override
  Future<ApiResponse<AuthUserResponse>> updateTimezone(
    UpdateUserTimezoneRequest request, {
    Map<String, dynamic>? extras,
  }) async {
    this.request = request;
    updateCalls++;
    if (error != null) throw error!;
    return response;
  }

  @override
  Future<ApiResponse<AuthUserResponse>> fetchMe() async {
    fetchCalls++;
    return response;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _RecordingStore implements SecureStore {
  final operations = <String>[];

  @override
  Future<String?> read(String key) async {
    operations.add('read');
    return null;
  }

  @override
  Future<void> write(String key, String value) async {
    operations.add('write');
  }

  @override
  Future<void> delete(String key) async {
    operations.add('delete');
  }
}
