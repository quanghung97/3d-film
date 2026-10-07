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

  test('reads the upcoming transits in the selected app language', () async {
    final adapter = _RecordingAdapter();
    final api = TransitApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    for (final languageCode in ['vi', 'en']) {
      final response = await api.getUpcomingTransits(languageCode);

      expect(adapter.request?.method, 'GET');
      expect(adapter.request?.path, '/home/upcoming-transits');
      expect(adapter.request?.queryParameters, {'language': languageCode});
      expect(response.data?.cards, isEmpty);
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
        // Answers both reads: each decodes only the keys it models.
        'data': {
          'asOf': '2026-09-21T02:00:00.000Z',
          'empty': true,
          'events': <Object?>[],
          'aspects': <Object?>[],
          'cards': <Object?>[],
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
