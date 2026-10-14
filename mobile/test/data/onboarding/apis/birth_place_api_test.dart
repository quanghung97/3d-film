import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/onboarding/apis/birth_place_api.dart';

void main() {
  test('gets birthplace candidates directly from Photon', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'features': [
          {
            'properties': {
              'osm_id': 19446790,
              'osm_key': 'place',
              'osm_value': 'town',
              'name': 'Tiên Điền',
              'city': 'Tiên Điền',
              'state': 'Hà Tĩnh',
              'country': 'Việt Nam',
            },
            'geometry': {
              'type': 'Point',
              'coordinates': [105.7951974, 18.6591211],
            },
          },
        ],
      },
    );
    final api = BirthPlaceApi(
      Dio(BaseOptions(baseUrl: 'https://photon.komoot.io'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.search(query: 'Tiên Điền');

    expect(adapter.request?.method, 'GET');
    expect(adapter.request?.path, '/api/');
    expect(adapter.request?.queryParameters, {
      'q': 'Tiên Điền',
      'limit': 7,
      'lang': 'default',
    });
    expect(response.features.single.city, 'Tiên Điền');
    expect(response.features.single.timezone, 'Asia/Ho_Chi_Minh');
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
