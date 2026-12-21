import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/di/network_module.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/network/journal_lease_interceptor.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('NetworkModule HTTP diagnostics', () {
    test('debug mode attaches the Talker Dio logger', () {
      final dio = _mainDio(debugDiagnosticsEnabled: true);

      expect(dio.interceptors.whereType<TalkerDioLogger>(), hasLength(1));
    });

    test('non-debug mode does not attach the Talker Dio logger', () {
      final dio = _mainDio(debugDiagnosticsEnabled: false);

      expect(dio.interceptors.whereType<TalkerDioLogger>(), isEmpty);
    });

    test('debug logger keeps journal requests filtered out', () {
      final dio = _mainDio(debugDiagnosticsEnabled: true);
      final logger = dio.interceptors.whereType<TalkerDioLogger>().single;
      final filter = logger.settings.requestFilter!;

      expect(filter(RequestOptions(path: '/notifications')), isTrue);
      expect(filter(RequestOptions(path: '/journal/entries')), isFalse);
    });

    test('debug logger filters expected cancelled request errors', () {
      final dio = _mainDio(debugDiagnosticsEnabled: true);
      final logger = dio.interceptors.whereType<TalkerDioLogger>().single;
      final filter = logger.settings.errorFilter!;

      expect(
        filter(
          DioException(
            requestOptions: RequestOptions(path: '/notifications'),
            type: DioExceptionType.cancel,
          ),
        ),
        isFalse,
      );
    });
  });

  group('NetworkModule Chucker inspector', () {
    test('is attached only when SHOW_CHUCKER enables it', () {
      final enabled = Dio();
      addChuckerInterceptor(enabled, enabled: true);
      final disabled = Dio();
      addChuckerInterceptor(disabled, enabled: false);

      expect(
        enabled.interceptors.whereType<ChuckerDioInterceptor>(),
        hasLength(1),
      );
      expect(disabled.interceptors.whereType<ChuckerDioInterceptor>(), isEmpty);
    });

    test('is off in builds without SHOW_CHUCKER', () {
      final dio = _mainDio(debugDiagnosticsEnabled: false);

      expect(dio.interceptors.whereType<ChuckerDioInterceptor>(), isEmpty);
    });

    test(
      'records ordinary requests but never private journal traffic',
      () async {
        SharedPreferences.setMockInitialValues({});
        final dio = Dio();
        addChuckerInterceptor(dio, enabled: true);
        final interceptor = dio.interceptors
            .whereType<ChuckerDioInterceptor>()
            .single;

        Future<int> recordedAfter(String path) async {
          final request = RequestOptions(path: path, baseUrl: 'https://x.test');
          interceptor.onRequest(request, RequestInterceptorHandler());
          final handler = ResponseInterceptorHandler();
          await interceptor.onResponse(
            Response<Object?>(
              requestOptions: request,
              statusCode: 200,
              data: {},
            ),
            handler,
          );
          final prefs = await SharedPreferences.getInstance();
          await prefs.reload();
          return prefs.getKeys().length;
        }

        expect(await recordedAfter('/journal/entries'), 0);
        expect(await recordedAfter('/ads/apple-attribution'), 0);
        expect(await recordedAfter('/notifications'), greaterThan(0));
      },
    );

    test('records chart Film requests that the console logger omits', () async {
      SharedPreferences.setMockInitialValues({});
      final dio = Dio();
      addChuckerInterceptor(dio, enabled: true);
      final interceptor = dio.interceptors
          .whereType<ChuckerDioInterceptor>()
          .single;
      final request = RequestOptions(
        path: '/vedic/chart-film',
        baseUrl: 'https://x.test',
      );

      interceptor.onRequest(request, RequestInterceptorHandler());
      await interceptor.onResponse(
        Response<Object?>(requestOptions: request, statusCode: 200, data: {}),
        ResponseInterceptorHandler(),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      expect(prefs.getKeys(), isNotEmpty);
    });
  });
}

Dio _mainDio({required bool debugDiagnosticsEnabled}) =>
    _TestNetworkModule(debugDiagnosticsEnabled).mainDio(
      LocalAuthSessionStore(_MemorySecureStore()),
      AppLanguageManager(),
      JournalLeaseStore(),
    );

final class _TestNetworkModule extends NetworkModule {
  _TestNetworkModule(this.debugDiagnosticsEnabled);

  @override
  final bool debugDiagnosticsEnabled;
}

final class _MemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}
