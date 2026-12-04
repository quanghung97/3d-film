import 'dart:async';

import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IFilmSkyRepository)
final class FilmSkyRepository implements IFilmSkyRepository {
  FilmSkyRepository(@Named(DioScope.main) this._dio);

  final Dio _dio;
  static final _planets = {
    for (final planet in AstrologyPlanet.values)
      if (planet != AstrologyPlanet.unknown) planet.wireValue: planet,
  };

  @override
  Stream<List<FilmSkySample>> read({
    required int atUtcMs,
    required bool includeTimeline,
  }) => Stream.multi((controller) {
    final cancelToken = CancelToken();
    controller.onCancel = cancelToken.cancel;
    unawaited(() async {
      try {
        final samples = await guardFailure(() async {
          final response = await _dio.post<Map<String, dynamic>>(
            '/vedic/sky-ephemeris',
            data: {'atUtcMs': atUtcMs, 'includeTimeline': includeTimeline},
            cancelToken: cancelToken,
          );
          return _decode(response.data, atUtcMs, includeTimeline);
        });
        if (!cancelToken.isCancelled) controller.add(samples);
      } catch (error, stack) {
        if (!cancelToken.isCancelled) controller.addError(error, stack);
      } finally {
        await controller.close();
      }
    }());
  });

  static List<FilmSkySample> _decode(
    Map<String, dynamic>? json,
    int atUtcMs,
    bool includeTimeline,
  ) {
    if (json case {
      'success': true,
      'data': {
        'frame': 'geocentric-ecliptic',
        'zodiac': 'lahiri',
        'samples': final List<dynamic> rows,
      },
    } when rows.isNotEmpty && rows.length <= (includeTimeline ? 113 : 1)) {
      final samples = <FilmSkySample>[];
      for (final row in rows) {
        final sample = decodeSample(row);
        if (samples.isNotEmpty && sample.utcMs <= samples.last.utcMs) {
          throw const FormatException('Unordered Film sky samples');
        }
        samples.add(sample);
      }
      if (samples.any((sample) => sample.utcMs == atUtcMs)) return samples;
    }
    throw const FormatException('Invalid Film sky response');
  }

  static FilmSkySample decodeSample(Object? json) {
    if (json case {
      'utcMs': final int utcMs,
      'bodies': final List<dynamic> bodies,
    }) {
      return FilmSkySample(utcMs: utcMs, bodies: _decodeBodies(bodies));
    }
    throw const FormatException('Invalid Film sky sample');
  }

  static List<FilmSkyBody> _decodeBodies(List<dynamic> rows) {
    final bodies = <AstrologyPlanet, FilmSkyBody>{};
    for (final row in rows) {
      if (row
          case {
            'planet': final String name,
            'longitudeDeg': final num longitude,
            'latitudeDeg': final num latitude,
            'distanceAu': final num distance,
            'longitudeSpeedDegPerDay': final num speed,
          }
          when longitude >= 0 &&
              longitude < 360 &&
              latitude >= -90 &&
              latitude <= 90 &&
              distance.isFinite &&
              distance >= 0 &&
              speed.isFinite) {
        final planet = _planets[name];
        if (planet != null && !bodies.containsKey(planet)) {
          bodies[planet] = FilmSkyBody(
            planet: planet,
            longitudeDeg: longitude.toDouble(),
            latitudeDeg: latitude.toDouble(),
            distanceAu: distance.toDouble(),
            longitudeSpeedDegPerDay: speed.toDouble(),
          );
          continue;
        }
      }
      throw const FormatException('Invalid Film sky body');
    }
    if (bodies.length != _planets.length) {
      throw const FormatException('Incomplete Film sky sample');
    }
    return [for (final planet in _planets.values) bodies[planet]!];
  }
}
