import 'package:json_annotation/json_annotation.dart';

/// Identity providers the app can sign in, link, or re-authenticate with.
///
/// The `@JsonValue` strings are the exact backend wire contract shared by
/// `POST auth/social`, `POST auth/link` and `POST journal/pin/reauth`
/// (`backend/src/modules/auth/enums/social-provider.enum.ts`, validated with
/// `@IsEnum`). They are also the values each native SDK is selected by, so the
/// same member travels from the tapped button to the request body and no
/// unrecognised provider can be constructed on the way.
///
/// Localized button copy is chosen by the presentation layer from its own
/// `AppLocalizations` keys; it is never derived from a member name.
enum SocialAuthProvider {
  @JsonValue('apple')
  apple,

  @JsonValue('google')
  google,

  @JsonValue('facebook')
  facebook,
}
