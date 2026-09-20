import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/rectification/apis/rectification_api.dart';
import 'package:lifelight/data/rectification/models/requests/select_proposed_time_request.dart';

void main() {
  test('lists the caller\'s sessions from the canonical path', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': [
          {
            'id': 'rect-session-1',
            'status': 'collecting',
            'isFirst': true,
            'timeRangeLimit': {'start': '10:00', 'end': '14:00'},
            'questionCount': 0,
            'proposedTimes': <Object?>[],
            'events': <Object?>[],
          },
        ],
      },
    );
    final api = RectificationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getSessions();

    expect(adapter.request?.method, 'GET');
    expect(adapter.request?.path, '/rectification/sessions');
    expect(response.requireData().single.id, 'rect-session-1');
  });

  test('applies a proposed time with the id in the path and body', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': {'sessionId': 'rect-session-1', 'status': 'applied'},
      },
    );
    final api = RectificationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    await api.apply(
      'rect-session-1',
      const SelectProposedTimeRequest(selectedTimeId: 'proposal-1'),
    );

    expect(adapter.request?.method, 'POST');
    expect(adapter.request?.path, '/rectification/rect-session-1/apply');
    // Wire key must be `selectedTimeId` — the backend's
    // `ApplyRectificationDto`/`SwapRectificationDto` declare exactly that
    // property, and the global `ValidationPipe` runs
    // `forbidNonWhitelisted: true`, so any other key is a guaranteed 400.
    expect(adapter.requestBody, {'selectedTimeId': 'proposal-1'});
  });

  test('swaps a proposed time with the id in the path and body', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': {'sessionId': 'rect-session-1', 'status': 'applied'},
      },
    );
    final api = RectificationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    await api.swap(
      'rect-session-1',
      const SelectProposedTimeRequest(selectedTimeId: 'proposal-2'),
    );

    expect(adapter.request?.method, 'POST');
    expect(adapter.request?.path, '/rectification/rect-session-1/swap');
    expect(adapter.requestBody, {'selectedTimeId': 'proposal-2'});
  });

  test('a 409 RES-002 conflict envelope survives through ApiException.error '
      'with the exact code, the same wrapping every repository applies', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': false,
        'message': 'Session is not Proposed',
        'error': {'code': 'RES-002'},
      },
      statusCode: 409,
    );
    final api = RectificationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    try {
      await api.apply(
        'rect-session-1',
        const SelectProposedTimeRequest(selectedTimeId: 'proposal-1'),
      );
      fail('expected a DioException for the 409 response');
    } catch (error, stackTrace) {
      final apiException = ApiException.error(error, stackTrace);
      expect(apiException.code, 'RES-002');
      expect(apiException.isConflict, isTrue);
    }
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody, this.statusCode = 200});

  final Map<String, dynamic> responseBody;
  final int statusCode;
  RequestOptions? request;
  Object? requestBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    if (requestStream != null) {
      final bytes = await requestStream.fold<BytesBuilder>(
        BytesBuilder(copy: false),
        (builder, chunk) => builder..add(chunk),
      );
      requestBody = jsonDecode(utf8.decode(bytes.takeBytes()));
    }
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
