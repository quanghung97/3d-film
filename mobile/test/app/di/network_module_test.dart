import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/di/network_module.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/network/journal_lease_interceptor.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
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
