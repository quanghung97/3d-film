import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed access to the `.env` file loaded into [dotenv] at startup.
///
/// This base project ships a single environment (no dev/prod flavor split —
/// see the `flutter-config-app-flavor` skill if/when one is needed later).
/// `main()` calls `dotenv.load()` before anything reads these getters.
abstract final class AppConfig {
  /// Backend base URL.
  static const String baseUrl = String.fromEnvironment('BASE_URL');

  /// Google OAuth **Web** client id, passed to `google_sign_in` as
  /// `serverClientId` so the issued id token's `aud` matches the backend's
  /// expected client id. Returns `null` when unset, leaving `google_sign_in`
  /// to fall back to the platform's native client id.
  static const String googleServerClientId =
      '641080366200-uft5e9rvr9344n6skm3nptlk1k9r3hli.apps.googleusercontent.com';
}
