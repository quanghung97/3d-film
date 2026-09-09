import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/apis/auth_api.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/data/auth/models/responses/auth_session_response.dart';
import 'package:lifelight/data/auth/repositories/auth_repository_impl.dart';

void main() {
  test('sends the backend social auth payload and maps the session', () async {
    final api = _RecordingAuthApi();
    final repository = AuthRepositoryImpl(api);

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
    });
    expect(session.accessToken, 'access-token');
    expect(session.user.id, 'user-1');
    expect(session.user.email, isNull);
    expect(session.entitlement.plan, 'free');
  });
}

final class _RecordingAuthApi implements AuthApi {
  SocialLoginRequest? request;

  @override
  Future<AuthSessionResponse> login(SocialLoginRequest request) async {
    this.request = request;
    return AuthSessionResponse.fromJson({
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
    });
  }
}
