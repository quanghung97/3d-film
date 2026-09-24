import 'package:dio/dio.dart';

/// The current journal lease lives only in memory and is never persisted.
class JournalLeaseStore {
  String? leaseId;

  void clear() => leaseId = null;
}

/// Sends the lease only to endpoints that read or change journal content.
class JournalLeaseInterceptor extends Interceptor {
  JournalLeaseInterceptor(this._lease);

  final JournalLeaseStore _lease;

  static const headerName = 'X-Journal-Lease-Id';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.remove(headerName);
    final uriPath = options.uri.path;
    final journalStart = uriPath.indexOf('/journal/');
    final path = journalStart < 0 ? uriPath : uriPath.substring(journalStart);
    final protected =
        path == '/journal/entries' ||
        path.startsWith('/journal/entries/') ||
        path == '/journal/calendar' ||
        path == '/journal/ai-optin';
    if (protected && _lease.leaseId != null) {
      options.headers[headerName] = _lease.leaseId;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final body = err.response?.data;
    if (err.response?.statusCode == 401 &&
        err.requestOptions.uri.path.contains('/journal/') &&
        body is Map<String, dynamic> &&
        (body['code'] == 'AUTH-013' ||
            (body['error'] is Map<String, dynamic> &&
                (body['error'] as Map<String, dynamic>)['code'] ==
                    'AUTH-013')) &&
        (err.requestOptions.headers[headerName] == null ||
            err.requestOptions.headers[headerName] == _lease.leaseId)) {
      _lease.clear();
    }
    handler.next(err);
  }
}
