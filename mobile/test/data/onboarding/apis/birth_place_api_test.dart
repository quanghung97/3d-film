import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/onboarding/apis/birth_place_api.dart';

void main() {
  test('gets birthplace candidates from the backend search route', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': [
          {
            'placeId': 19446790,
            'displayName': 'Tiên Điền, Hà Tĩnh, Việt Nam',
            'latitude': 18.6591211,
            'longitude': 105.7951974,
            'timezone': 'Asia/Ho_Chi_Minh',
            'city': 'Tiên Điền',
            'country': 'Việt Nam',
          },
        ],
      },
    );
    final api = BirthPlaceApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.search(query: 'Tiên Điền');

    expect(adapter.request?.method, 'GET');
    expect(adapter.request?.path, '/onboarding/birth-places/search');
    expect(adapter.request?.queryParameters, {'q': 'Tiên Điền'});
    expect(response.data?.single.city, 'Tiên Điền');
    expect(response.data?.single.timezone, 'Asia/Ho_Chi_Minh');
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody});

  final Map<String, dynamic> responseBody;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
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
