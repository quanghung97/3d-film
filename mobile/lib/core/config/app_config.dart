import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed access to the `.env` file loaded into [dotenv] at startup.
///
/// This base project ships a single environment (no dev/prod flavor split —
/// see the `flutter-config-app-flavor` skill if/when one is needed later).
/// `main()` calls `dotenv.load()` before anything reads these getters.
abstract final class AppConfig {
  /// Backend base URL.
  ///
  /// Defaults to a temporary placeholder API (https://dummyjson.com) so the
  /// Retrofit → repository → bloc pipeline is exercised end-to-end before a
  /// real backend exists.
  /// TODO(replace-api): point this at the real backend once available.
  static String get baseUrl {
    final value = dotenv.env['BASE_URL'];
    return (value == null || value.isEmpty) ? 'https://dummyjson.com' : value;
  }

  /// Google OAuth **Web** client id, passed to `google_sign_in` as
  /// `serverClientId` so the issued id token's `aud` matches the backend's
  /// expected client id. Returns `null` when unset, leaving `google_sign_in`
  /// to fall back to the platform's native client id.
  static String? get googleServerClientId {
    final value = dotenv.env['GOOGLE_SERVER_CLIENT_ID'];
    return (value == null || value.isEmpty) ? null : value;
  }
}
