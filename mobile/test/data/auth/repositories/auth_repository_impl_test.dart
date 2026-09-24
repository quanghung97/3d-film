import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/apis/auth_api.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/data/auth/repositories/auth_repository_impl.dart';
import 'package:lifelight/core/storage/installation_id.dart';
import 'package:lifelight/core/storage/secure_store.dart';

void main() {
  test('sends the backend social auth payload and maps the session', () async {
    final api = _RecordingAuthApi();
    final repository = AuthRepositoryImpl(api, InstallationId(_MemoryStore()));

    final session = await repository.loginWithSocial(
      provider: 'google',
      idToken: 'provider-id-token',
      language: 'vi',
      timezone: 'Asia/Ho_Chi_Minh',
    );

    expect(api.request?.toJson(), {
      'provider': 'google',
      'id_token': 'provider-id-token',
      'language': 'vi',
      'timezone': 'Asia/Ho_Chi_Minh',
      'installationId': isNotEmpty,
    });
    expect(session.accessToken, 'access-token');
    expect(session.user.id, 'user-1');
    expect(session.user.email, isNull);
    expect(session.entitlement.plan, PaymentPlan.free);
  });

  test('forwards the provider authorization code when supplied', () async {
    final api = _RecordingAuthApi();
    final repository = AuthRepositoryImpl(api, InstallationId(_MemoryStore()));

    await repository.loginWithSocial(
      provider: 'google',
      idToken: 'provider-id-token',
      language: 'en',
      authorizationCode: 'provider-authorization-code',
    );

    expect(
      api.request?.toJson()['authorization_code'],
      'provider-authorization-code',
    );
  });

  test('calls the backend logout endpoint', () async {
    final api = _RecordingAuthApi();
    final repository = AuthRepositoryImpl(api, InstallationId(_MemoryStore()));

    await repository.logout();

    expect(api.logoutCalls, 1);
  });
}

final class _MemoryStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final class _RecordingAuthApi implements AuthApi {
  SocialLoginRequest? request;
  int logoutCalls = 0;

  @override
  Future<ApiResponse<AuthSessionResponse>> login(
    SocialLoginRequest request,
  ) async {
    this.request = request;
    return ApiResponse(
      success: true,
      message: 'OK',
      data: AuthSessionResponse.fromJson({
        'access_token': 'access-token',
        'refresh_token': 'refresh-token',
        'token_type': 'Bearer',
        'expires_in': 3600,
        'user': {
          'user_id': 'user-1',
          'is_new_user': false,
          'has_completed_onboarding': true,
          'language': 'vi',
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
      }),
    );
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
  }
}
