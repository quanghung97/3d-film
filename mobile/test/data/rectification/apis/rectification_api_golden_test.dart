import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/rectification/apis/rectification_api.dart';
import 'package:lifelight/data/rectification/models/requests/select_proposed_time_request.dart';

import '../../../support/rectification_wire_golden.dart';

/// Asserts the wire key `SelectProposedTimeRequest` sends against
/// `contracts/rectification/wire-golden.json`'s `applyRequestBody`/
/// `swapRequestBody` — the literal body the backend e2e spec sent and got a
/// 200 for (not a name copied from the DTO source by hand). A key rename on
/// either side fails this test instead of a 400 that only shows up at
/// runtime (see `rectification_api_test.dart` for the existing hand-typed
/// coverage of these same endpoints).
void main() {
  final golden = loadRectificationWireGolden();

  test('apply sends exactly the golden applyRequestBody keys', () async {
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

    expect(
      (adapter.requestBody as Map<String, dynamic>).keys.toSet(),
      (golden['applyRequestBody'] as Map<String, dynamic>).keys.toSet(),
    );
  });

  test('swap sends exactly the golden swapRequestBody keys', () async {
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

    expect(
      (adapter.requestBody as Map<String, dynamic>).keys.toSet(),
      (golden['swapRequestBody'] as Map<String, dynamic>).keys.toSet(),
    );
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody, this.statusCode = 200});

  final Map<String, dynamic> responseBody;
  final int statusCode;
  Object? requestBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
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
