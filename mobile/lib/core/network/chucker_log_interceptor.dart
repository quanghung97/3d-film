import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:dio/dio.dart';

/// Records traffic for the Chucker inspector, skipping requests that
/// [canLog] rejects (the same private requests the Talker logger omits).
final class ChuckerLogInterceptor extends ChuckerDioInterceptor {
  ChuckerLogInterceptor(this.canLog);

  /// Whether a request may be recorded.
  final bool Function(RequestOptions request) canLog;

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    if (!canLog(response.requestOptions)) return handler.next(response);
    return super.onResponse(response, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!canLog(err.requestOptions)) return handler.next(err);
    return super.onError(err, handler);
  }
}
