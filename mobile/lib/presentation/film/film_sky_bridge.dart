import 'dart:async';
import 'dart:convert';

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:flutter/services.dart';

/// Owns the WebView's current sky request for one Film screen.
final class FilmSkyBridge {
  FilmSkyBridge(this._repository, {required this.runJavaScript});

  final IFilmSkyRepository _repository;
  final Future<void> Function(String script) runJavaScript;
  StreamSubscription<List<FilmSkySample>>? _subscription;
  int? _requestId;

  bool handleMessage(Map<String, dynamic> message) {
    switch (message) {
      case {'type': 'sky.cancel', 'requestId': final int id}:
        if (id == _requestId) cancel();
        return true;
      case {
        'type': 'sky.request',
        'requestId': final int id,
        'atUtcMs': final int atUtcMs,
        'includeTimeline': final bool includeTimeline,
      }:
        cancel();
        _requestId = id;
        var delivered = false;
        _subscription = _repository
            .read(atUtcMs: atUtcMs, includeTimeline: includeTimeline)
            .listen(
              (samples) {
                delivered = true;
                unawaited(_reply(id, samples));
              },
              onError: (Object _) {
                delivered = true;
                unawaited(_reply(id, null));
              },
              onDone: () {
                if (!delivered) unawaited(_reply(id, null));
              },
            );
        return true;
      default:
        return false;
    }
  }

  void cancel() {
    _requestId = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  Future<void> _reply(int id, List<FilmSkySample>? samples) async {
    if (_requestId != id) return;
    final data = jsonEncode(
      samples
          ?.map(
            (sample) => {
              'utcMs': sample.utcMs,
              'bodies': [
                for (final body in sample.bodies)
                  {
                    'planet': body.planet.wireValue,
                    'longitudeDeg': body.longitudeDeg,
                    'latitudeDeg': body.latitudeDeg,
                    'distanceAu': body.distanceAu,
                    'longitudeSpeedDegPerDay': body.longitudeSpeedDegPerDay,
                  },
              ],
            },
          )
          .toList(),
    );
    try {
      await runJavaScript(
        'window.AstaraFilm?.receiveSky?.($id, JSON.parse(${jsonEncode(data)}));',
      );
    } on PlatformException {
      // The retained WebView can close while a sample is in flight.
    }
  }
}
