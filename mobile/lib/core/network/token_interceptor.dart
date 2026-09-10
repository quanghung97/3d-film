import 'package:dio/dio.dart';
import 'package:lifelight/core/storage/secure_store.dart';

/// Attaches the stored access token as a bearer header on every request.
///
/// Token refresh-on-401 is intentionally out of scope for this base project.
/// The interceptor only reads the stored token — auth endpoints that mint the
/// session are public, so sending a stale token does not gate social sign-in.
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
