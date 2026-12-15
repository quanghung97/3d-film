import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/network/accept_language_interceptor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses the latest runtime language on each request', () async {
    final manager = AppLanguageManager()..updateLanguage('vi');
    final interceptor = AcceptLanguageInterceptor(manager);
    final first = _RecordingHandler();
    final second = _RecordingHandler();

    interceptor.onRequest(RequestOptions(path: '/first'), first);
    manager.updateLanguage('en');
    interceptor.onRequest(RequestOptions(path: '/second'), second);

    expect(first.nextOptions.headers['Accept-Language'], 'vi');
    expect(second.nextOptions.headers['Accept-Language'], 'en');
  });
}

final class _RecordingHandler extends RequestInterceptorHandler {
  late RequestOptions nextOptions;

  @override
  void next(RequestOptions requestOptions) {
    nextOptions = requestOptions;
  }
}
