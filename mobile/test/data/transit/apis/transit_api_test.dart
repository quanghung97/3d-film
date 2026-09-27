import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/transit/apis/transit_api.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';

void main() {
  test('serializes every astrology mode with its exact wire value', () async {
    for (final entry in const {
      AstrologyMode.western: 'western',
      AstrologyMode.vedic: 'vedic',
    }.entries) {
      final adapter = _RecordingAdapter();
      final api = TransitApi(
        Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter,
      );

      await api.getLatest(entry.key.wireValue);

      expect(adapter.request?.queryParameters, {'mode': entry.value});
    }
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'message': 'OK',
        'data': {
          'asOf': '2026-09-21T02:00:00.000Z',
          'empty': true,
          'events': <Object?>[],
          'aspects': <Object?>[],
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
