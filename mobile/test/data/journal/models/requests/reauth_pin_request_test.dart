import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/data/journal/models/requests/reauth_pin_request.dart';

void main() {
  test('serializes each provider as its exact backend wire value', () {
    // `POST journal/pin/reauth` shares the auth provider contract, so these
    // three strings must stay byte-identical to the sign-in body.
    expect(
      [
        const ReauthPinRequest(
          provider: SocialAuthProvider.apple,
          idToken: 'id-token',
        ).toJson()['provider'],
        const ReauthPinRequest(
          provider: SocialAuthProvider.google,
          idToken: 'id-token',
        ).toJson()['provider'],
        const ReauthPinRequest(
          provider: SocialAuthProvider.facebook,
          idToken: 'id-token',
        ).toJson()['provider'],
      ],
      ['apple', 'google', 'facebook'],
    );
  });

  test('sends the identity token under the id_token wire key', () {
    const request = ReauthPinRequest(provider: SocialAuthProvider.apple, idToken: 'id-token');

    expect(request.toJson(), {'provider': 'apple', 'id_token': 'id-token'});
  });

  test('rejects a provider outside the closed backend set', () {
    // PIN recovery grants a reset token, so an unrecognised provider must fail
    // at construction rather than reach the reauthentication endpoint.
    expect(
      () => ReauthPinRequest.fromJson(const {
        'provider': 'twitter',
        'id_token': 'id-token',
      }),
      throwsArgumentError,
    );
  });
}
