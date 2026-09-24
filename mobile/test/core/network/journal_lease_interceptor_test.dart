import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/journal_lease_interceptor.dart';

void main() {
  test('adds current lease only on journal content requests', () {
    final lease = JournalLeaseStore()..leaseId = 'lease-one';
    final interceptor = JournalLeaseInterceptor(lease);
    final paths = [
      '/journal/entries',
      '/journal/entries/entry-1',
      '/journal/calendar',
      '/journal/ai-optin',
    ];
    for (final path in paths) {
      final handler = _RecordingHandler();
      interceptor.onRequest(RequestOptions(path: path), handler);
      expect(handler.options.headers['X-Journal-Lease-Id'], 'lease-one');
    }
    for (final path in [
      '/journal/pin/status',
      '/journal/unlock',
      '/journal/pin/reset',
      '/journal/keepalive',
      '/journal/lock',
      '/profile',
    ]) {
      final handler = _RecordingHandler();
      interceptor.onRequest(RequestOptions(path: path), handler);
      expect(
        handler.options.headers.containsKey('X-Journal-Lease-Id'),
        isFalse,
      );
    }
  });

  test('prefixed journal routes receive the lease too', () {
    final lease = JournalLeaseStore()..leaseId = 'lease-one';
    final handler = _RecordingHandler();
    JournalLeaseInterceptor(
      lease,
    ).onRequest(RequestOptions(path: '/api/v1/journal/entries'), handler);
    expect(handler.options.headers['X-Journal-Lease-Id'], 'lease-one');
  });

  test('clears stale headers on retry after lease is discarded', () {
    final lease = JournalLeaseStore()..leaseId = 'lease-one';
    final interceptor = JournalLeaseInterceptor(lease);
    final options = RequestOptions(path: '/journal/entries');
    interceptor.onRequest(options, _RecordingHandler());
    lease.clear();
    interceptor.onRequest(options, _RecordingHandler());
    expect(options.headers.containsKey('X-Journal-Lease-Id'), isFalse);
  });

  test('non-journal AUTH-013 errors do not clear the lease', () {
    final lease = JournalLeaseStore()..leaseId = 'lease-one';
    final interceptor = JournalLeaseInterceptor(lease);
    interceptor.onError(
      DioException(
        requestOptions: RequestOptions(path: '/profile'),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/profile'),
          statusCode: 401,
          data: {'code': 'AUTH-013'},
        ),
        type: DioExceptionType.badResponse,
      ),
      _RecordingErrorHandler(),
    );
    expect(lease.leaseId, 'lease-one');
  });

  test('a stale refusal cannot clear a newer unlocked lease', () {
    final lease = JournalLeaseStore()..leaseId = 'old-lease';
    final interceptor = JournalLeaseInterceptor(lease);
    final request = RequestOptions(path: '/journal/entries');
    interceptor.onRequest(request, _RecordingHandler());
    lease.leaseId = 'new-lease';

    interceptor.onError(
      DioException(
        requestOptions: request,
        response: Response<dynamic>(
          requestOptions: request,
          statusCode: 401,
          data: {'code': 'AUTH-013'},
        ),
        type: DioExceptionType.badResponse,
      ),
      _RecordingErrorHandler(),
    );
    expect(lease.leaseId, 'new-lease');
  });

  test('journal lock refusal clears only the journal lease', () {
    final lease = JournalLeaseStore()..leaseId = 'lease-one';
    final interceptor = JournalLeaseInterceptor(lease);
    final handler = _RecordingErrorHandler();
    final error = DioException(
      requestOptions: RequestOptions(path: '/journal/entries'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/journal/entries'),
        statusCode: 401,
        data: {
          'error': {'code': 'AUTH-013'},
        },
      ),
      type: DioExceptionType.badResponse,
    );
    interceptor.onError(error, handler);
    expect(lease.leaseId, isNull);
    expect(handler.error, same(error));
  });
}

final class _RecordingHandler extends RequestInterceptorHandler {
  late RequestOptions options;

  @override
  void next(RequestOptions requestOptions) => options = requestOptions;
}

final class _RecordingErrorHandler extends ErrorInterceptorHandler {
  late DioException error;

  @override
  void next(DioException err) => error = err;
}
