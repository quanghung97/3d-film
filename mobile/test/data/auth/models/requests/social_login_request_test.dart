import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/auth/models/requests/social_login_request.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';

void main() {
  test('only sends reactivation consent when explicitly supplied', () {
    final ordinary = SocialLoginRequest.fromEntity(
      provider: SocialAuthProvider.google,
      idToken: 'provider-token',
    );
    final confirmed = SocialLoginRequest.fromEntity(
      provider: SocialAuthProvider.google,
      idToken: 'provider-token',
      reactivateAccount: true,
    );
    expect(ordinary.toJson().containsKey('reactivate_account'), isFalse);
    expect(confirmed.toJson()['reactivate_account'], isTrue);
  });

  test('redacts provider credentials from diagnostics', () {
    const request = SocialLoginRequest(
      provider: SocialAuthProvider.google,
      idToken: 'provider-id-token-secret',
      language: 'en',
      authorizationCode: 'authorization-code-secret',
    );

    expect(request.toString(), isNot(contains('provider-id-token-secret')));
    expect(request.toString(), isNot(contains('authorization-code-secret')));
  });

  test('serializes each provider as its exact backend wire value', () {
    // The backend validates `provider` against the closed apple/google/facebook
    // set, so these three strings are the contract and must not drift.
    expect(
      [
        SocialLoginRequest.fromEntity(
          provider: SocialAuthProvider.apple,
          idToken: 'provider-id-token',
        ).toJson()['provider'],
        SocialLoginRequest.fromEntity(
          provider: SocialAuthProvider.google,
          idToken: 'provider-id-token',
        ).toJson()['provider'],
        SocialLoginRequest.fromEntity(
          provider: SocialAuthProvider.facebook,
          idToken: 'provider-id-token',
        ).toJson()['provider'],
      ],
      ['apple', 'google', 'facebook'],
    );
  });

  test('rejects a provider outside the closed backend set', () {
    // A request that cannot be authenticated must never be constructible: the
    // backend rejects anything but apple/google/facebook, so an unrecognised
    // provider has to fail here rather than travel to the network.
    expect(
      () => SocialLoginRequest.fromJson(const {
        'provider': 'twitter',
        'id_token': 'provider-id-token',
        'language': 'en',
      }),
      throwsArgumentError,
    );
  });

  test('serializes the social auth request payload', () {
    final request = SocialLoginRequest.fromEntity(
      provider: SocialAuthProvider.google,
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
      provider: SocialAuthProvider.google,
      idToken: 'provider-id-token',
      installationId: 'installation-123',
    );

    expect(request.toJson()['installationId'], 'installation-123');
    expect(request.toJson().containsKey('installation_id'), isFalse);
  });

  test('serializes the optional IANA timezone when supplied', () {
    final request = SocialLoginRequest.fromEntity(
      provider: SocialAuthProvider.apple,
      idToken: 'provider-id-token',
      language: 'vi',
      timezone: 'Asia/Ho_Chi_Minh',
    );

    expect(request.toJson()['timezone'], 'Asia/Ho_Chi_Minh');
    expect(request.toJson()['language'], 'vi');
  });

  test('serializes the optional authorization_code when supplied', () {
    final request = SocialLoginRequest.fromEntity(
      provider: SocialAuthProvider.google,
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
      provider: SocialAuthProvider.google,
      idToken: 'provider-id-token',
    );

    expect(request.toJson().containsKey('authorization_code'), isFalse);
  });

  test('serializes the optional full_name when supplied', () {
    final request = SocialLoginRequest.fromEntity(
      provider: SocialAuthProvider.apple,
      idToken: 'provider-id-token',
      fullName: 'Apple Alice',
    );

    expect(request.toJson()['full_name'], 'Apple Alice');
  });

  test('omits full_name from the payload when not supplied', () {
    // The backend runs forbidNonWhitelisted, so a null full_name must be
    // absent from the body rather than sent as an explicit null.
    final request = SocialLoginRequest.fromEntity(
      provider: SocialAuthProvider.google,
      idToken: 'provider-id-token',
    );

    expect(request.toJson().containsKey('full_name'), isFalse);
  });
}
