// ignore_for_file: avoid_redundant_argument_values

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/config/app_config.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/network/accept_language_interceptor.dart';
import 'package:lifelight/core/network/dio_scope.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

/// Injectable module providing the shared singletons every feature API
/// depends on: the raw secure storage and the configured [Dio] for
/// [DioScope.main].
@module
abstract class NetworkModule {
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @Named(DioScope.main)
  @lazySingleton
  Dio mainDio(SecureStore store, AppLanguageManager appLanguageManager) {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
      ),
    );
    dio.interceptors.add(
      TokenInterceptor(dio: dio, refreshDio: dio, store: store),
    );
    dio.interceptors.add(AcceptLanguageInterceptor(appLanguageManager));
    if (kDebugMode) dio.interceptors.add(_logger());
    return dio;
  }

  /// Dedicated public-client configuration for OpenStreetMap Nominatim.
  ///
  /// This client intentionally does not carry the app's bearer-token
  /// interceptor because the request goes directly to the public geocoder.
  @Named(DioScope.nominatim)
  @lazySingleton
  Dio nominatimDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://nominatim.openstreetmap.org',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          Headers.acceptHeader: 'application/json',
          'User-Agent': 'LifelightMobile/1.0',
        },
      ),
    );
    if (kDebugMode) dio.interceptors.add(_logger());
    return dio;
  }

  TalkerDioLogger _logger() => TalkerDioLogger(
    talker: appTalker,
    settings: const TalkerDioLoggerSettings(printRequestHeaders: true),
  );
}
