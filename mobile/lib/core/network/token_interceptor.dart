import 'package:dio/dio.dart';
import 'package:lifelight/core/storage/secure_store.dart';

/// Attaches the stored access token as a bearer header on every request.
///
/// Token refresh-on-401 is intentionally out of scope for this base project;
/// swap in a real refresh flow once the backend contract is final. The
/// interceptor only reads the stored token — auth endpoints that mint the
/// session must not require one, but sending a stale token is harmless since
/// the placeholder backend ignores it on public routes.
class TokenInterceptor extends Interceptor {
  TokenInterceptor(this._store);

  final SecureStore _store;

  static const accessTokenKey = 'app.access_token';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await getAccessToken();
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<String> getAccessToken() async {
    final token = await _store.read(accessTokenKey);
    return token ?? '';
  }
}
