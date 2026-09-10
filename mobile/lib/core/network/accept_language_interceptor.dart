import 'package:dio/dio.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';

/// Adds the current app language to every request sent through the main Dio.
class AcceptLanguageInterceptor extends Interceptor {
  AcceptLanguageInterceptor(this._appLanguageManager);

  final AppLanguageManager _appLanguageManager;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _appLanguageManager.languageCode;
    handler.next(options);
  }
}
