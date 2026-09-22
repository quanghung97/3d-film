import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/interpretation/apis/interpretation_api.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

void main() {
  test('sends the backend interpretation query shape', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': {
          'domain': 'career',
          'timeScope': 'day',
          'scopeDate': '2026-09-22',
          'mode': 'vedic',
          'interpretationStyle': 'beginner_friendly',
          'interpretationLength': 'brief',
          'content': 'Career reading',
          'generatedAt': '2026-09-22T08:00:00.000Z',
        },
      },
    );
    final api = InterpretationApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getInterpretation(
      InterpretationDeepDiveRequest.forDomain(
        InterpretationDomain.career,
        now: DateTime(2026, 9, 22),
      ),
    );

    expect(adapter.queryParameters, {
      'domain': 'career',
      'scope': 'day',
      'date': '2026-09-22',
    });
    expect(response.data?.content, 'Career reading');
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody});

  final Object responseBody;
  Map<String, dynamic>? queryParameters;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    queryParameters = options.queryParameters.cast<String, dynamic>();
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
