import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/user/apis/user_api.dart';
import 'package:lifelight/data/user/models/update_user_timezone_request.dart';
import 'package:lifelight/data/user/repositories/user_repository_iml.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

void main() {
  late _RecordingUserApi api;
  late _RecordingStore store;
  late IUserRepository repository;

  setUp(() {
    api = _RecordingUserApi();
    store = _RecordingStore();
    repository = UserRepositoryImpl(api, store);
  });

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
