import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';

void main() {
  test('redacts provider credentials from diagnostics', () {
    const request = SocialLoginRequest(
      provider: 'google',
      idToken: 'provider-id-token-secret',
      language: 'en',
      authorizationCode: 'authorization-code-secret',
    );

    expect(request.toString(), isNot(contains('provider-id-token-secret')));
    expect(request.toString(), isNot(contains('authorization-code-secret')));
  });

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

  test('serializes the installation identifier with the backend wire key', () {
    final request = SocialLoginRequest.fromEntity(
      provider: 'google',
      idToken: 'provider-id-token',
      installationId: 'installation-123',
    );

    expect(request.toJson()['installationId'], 'installation-123');
    expect(request.toJson().containsKey('installation_id'), isFalse);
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

  test('serializes the optional authorization_code when supplied', () {
    final request = SocialLoginRequest.fromEntity(
      provider: 'google',
      idToken: 'provider-id-token',
      authorizationCode: 'provider-authorization-code',
    );

    expect(
      request.toJson()['authorization_code'],
      'provider-authorization-code',
    );
  });

  test('omits authorization_code from the payload when not supplied', () {
    final request = SocialLoginRequest.fromEntity(
      provider: 'google',
      idToken: 'provider-id-token',
    );

    expect(request.toJson().containsKey('authorization_code'), isFalse);
  });

  test('serializes the optional full_name when supplied', () {
    final request = SocialLoginRequest.fromEntity(
      provider: 'apple',
      idToken: 'provider-id-token',
      fullName: 'Apple Alice',
    );

    expect(request.toJson()['full_name'], 'Apple Alice');
  });

  test('omits full_name from the payload when not supplied', () {
    // The backend runs forbidNonWhitelisted, so a null full_name must be
    // absent from the body rather than sent as an explicit null.
    final request = SocialLoginRequest.fromEntity(
      provider: 'google',
      idToken: 'provider-id-token',
    );

    expect(request.toJson().containsKey('full_name'), isFalse);
  });
}
