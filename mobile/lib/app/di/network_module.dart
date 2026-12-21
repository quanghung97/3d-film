// ignore_for_file: avoid_redundant_argument_values

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/config/app_config.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/network/accept_language_interceptor.dart';
import 'package:astara/core/network/chucker_log_interceptor.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/core/network/journal_lease_interceptor.dart';
import 'package:astara/core/network/token_interceptor.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

/// Private traffic that no inspector may record.
bool _canRecord(RequestOptions request) =>
    !request.uri.path.contains('/journal/') &&
    !request.uri.path.endsWith('/ads/apple-attribution');

/// The console logger also omits chart Film polling, whose manifests are large.
bool _canLog(RequestOptions request) =>
    _canRecord(request) && !request.uri.path.endsWith('/vedic/chart-film');

/// Records API traffic for the Chucker inspector when [enabled]
/// (`SHOW_CHUCKER`). A top-level function rather than a module getter: every
/// public module member becomes an injectable dependency, and a second `bool`
/// would collide with [NetworkModule.debugDiagnosticsEnabled].
@visibleForTesting
void addChuckerInterceptor(Dio dio, {required bool enabled}) {
  if (enabled) dio.interceptors.add(ChuckerLogInterceptor(_canRecord));
}

/// Injectable module providing storage and separate backend/public API clients.
@module
abstract class NetworkModule {
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  JournalLeaseStore get journalLeaseStore => JournalLeaseStore();

  @Named(DioScope.photon)
  @lazySingleton
  Dio get photonDio {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://photon.komoot.io',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          Headers.acceptHeader: Headers.jsonContentType,
          // Photon rejects the default Dart user agent with nginx 403.
          'User-Agent': 'AstaraMobile/1.0',
        },
      ),
    );
    if (debugDiagnosticsEnabled) dio.interceptors.add(_logger());
    return dio;
  }

  @Named(DioScope.main)
  @lazySingleton
  Dio mainDio(
    LocalAuthSessionStore sessionStore,
    AppLanguageManager appLanguageManager,
    JournalLeaseStore journalLeaseStore,
  ) {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
      ),
    );
    dio.interceptors.add(
      TokenInterceptor(
        dio: dio,
        refreshDio: dio,
        sessionTokens: sessionStore,
        // Resolved lazily: the bloc reaches this Dio through its own
        // repositories, so reading it eagerly here would close a cycle.
        onSessionExpired: (code) {
          journalLeaseStore.clear();
          sl<AuthBloc>().add(AuthEvent.sessionExpired(code));
        },
      ),
    );
    dio.interceptors.add(AcceptLanguageInterceptor(appLanguageManager));
    dio.interceptors.add(JournalLeaseInterceptor(journalLeaseStore));
    if (debugDiagnosticsEnabled) dio.interceptors.add(_logger());
    addChuckerInterceptor(dio, enabled: AppConfig.showChucker);
    return dio;
  }

  @visibleForTesting
  bool get debugDiagnosticsEnabled => kDebugMode || AppConfig.showChucker;

  TalkerDioLogger _logger() => TalkerDioLogger(
    talker: appTalker,
    settings: TalkerDioLoggerSettings(
      printRequestHeaders: true,
      // The recovery request/response contains provider credentials and reset proofs.
      requestFilter: _canLog,
      responseFilter: (response) => _canLog(response.requestOptions),
      errorFilter: (error) =>
          !CancelToken.isCancel(error) && _canLog(error.requestOptions),
    ),
  );
}
