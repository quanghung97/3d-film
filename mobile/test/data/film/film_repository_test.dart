import 'dart:convert';
import 'dart:typed_data';

import 'package:astara/data/film/film_repository.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'polls the authenticated API and sends retry only on the first call',
    () async {
      final adapter = _FixtureAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      final repository = FilmRepository(dio);
      final manifest = await repository
          .watch(locale: 'vi', retry: true, mode: AstrologyMode.western)
          .single;

      expect(manifest.filmId, 'verified-film');
      expect(manifest.toJson()['locale'], 'vi');
      expect(manifest.toJson()['mode'], 'western');
      expect(adapter.requests.map((request) => request.uri.path), [
        '/api/v1/vedic/chart-film',
        '/api/v1/vedic/chart-film',
      ]);
      expect(adapter.requests.map((request) => request.data), [
        {'locale': 'vi', 'mode': 'western', 'retry': true},
        {'locale': 'vi', 'mode': 'western'},
      ]);
    },
  );
}

final class _FixtureAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final data = requests.length == 1
        ? {'status': 'pending', 'retryAfterMs': 1}
        : {
            'status': 'ready',
            'manifest': {
              'filmId': 'verified-film',
              'status': 'committed',
              'registryVersion': '1.0',
              'policyVersion': '1.0',
              'chartRevision': '2026-12-02T05:00:00.000Z',
              'dashaAsOf': '2026-12-02',
              'knowledgeVersion': 'core-vedic-d1-v1',
              'openingScene': 'OPENING',
              'endingScene': 'ENDING',
              'locale': 'vi',
              'mode': 'western',
              'readings': <Object>[],
            },
          };
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
