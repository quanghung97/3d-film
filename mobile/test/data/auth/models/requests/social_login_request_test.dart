import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';

void main() {
  test('serializes the social auth request payload', () {
    final request = SocialLoginRequest.fromEntity(
      provider: 'google',
      idToken: 'provider-id-token',
    );

    expect(request.toJson(), {
      'provider': 'google',
      'id_token': 'provider-id-token',
      'language': 'en',
      'timezone': null,
    });
  });

  test('serializes the optional IANA timezone when supplied', () {
    final request = SocialLoginRequest.fromEntity(
      provider: 'apple',
      idToken: 'provider-id-token',
      language: 'vi',
      timezone: 'Asia/Ho_Chi_Minh',
    );

    expect(request.toJson()['timezone'], 'Asia/Ho_Chi_Minh');
    expect(request.toJson()['language'], 'vi');
  });
}
