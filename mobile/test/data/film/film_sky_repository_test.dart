import 'dart:convert';
import 'dart:typed_data';

import 'package:astara/data/film/film_sky_repository.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final _at = DateTime.utc(2026, 12, 4, 3).millisecondsSinceEpoch;

void main() {
  test(
    'posts the selected UTC instant and decodes the Lahiri bodies',
    () async {
      final adapter = _SkyAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final repository = FilmSkyRepository(dio);

      final samples = await repository
          .read(atUtcMs: _at, includeTimeline: false)
          .single;
      expect(adapter.request.method, 'POST');
      expect(adapter.request.uri.path, '/api/v1/vedic/sky-ephemeris');
      expect(adapter.request.data, {'atUtcMs': _at, 'includeTimeline': false});

      final sample = samples.single;
      expect(sample.utcMs, _at);
      expect(sample.bodies, hasLength(12));
      final moon = sample.bodies.singleWhere(
        (body) => body.planet == AstrologyPlanet.moon,
      );
      expect(moon.longitudeDeg, 172.336468);
      expect(moon.latitudeDeg, -1.2);
      expect(moon.distanceAu, 0.0026);
      expect(moon.longitudeSpeedDegPerDay, 12.704945);
    },
  );

  test('rejects an incomplete ephemeris sample before it reaches Film', () {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = _SkyAdapter(complete: false);
    addTearDown(dio.close);
    final repository = FilmSkyRepository(dio);

    return expectLater(
      repository.read(atUtcMs: _at, includeTimeline: false).single,
      throwsA(isA<AppFailure>()),
    );
  });
}

final class _SkyAdapter implements HttpClientAdapter {
  _SkyAdapter({this.complete = true});

  final bool complete;
  late RequestOptions request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    final bodyCodes = [
      'Sun',
      'Moon',
      'Mercury',
      'Venus',
      'Mars',
      'Jupiter',
      'Saturn',
      'Uranus',
      'Neptune',
      'Pluto',
      'Rahu',
      if (complete) 'Ketu',
    ];
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {
          'frame': 'geocentric-ecliptic',
          'zodiac': 'lahiri',
          'samples': [
            {
              'utcMs': _at,
              'bodies': [
                for (final planet in bodyCodes)
                  {
                    'planet': planet,
                    'longitudeDeg': 172.336468,
                    'latitudeDeg': -1.2,
                    'distanceAu': 0.0026,
                    'longitudeSpeedDegPerDay': 12.704945,
                  },
              ],
            },
          ],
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
