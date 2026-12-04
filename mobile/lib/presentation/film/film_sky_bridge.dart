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
  bool _eventScene = false;

  bool handleMessage(Map<String, dynamic> message) {
    switch (message) {
      case {'type': final String type, 'requestId': final int id}
          when type == 'sky.cancel' || type == 'upcoming.scene.cancel':
        if (id == _requestId &&
            _eventScene == (type == 'upcoming.scene.cancel')) {
          cancel();
        }
        return true;
      case {
            'type': final String type,
            'requestId': final int id,
            'atUtcMs': final int atUtcMs,
            'includeTimeline': final bool includeTimeline,
          }
          when type == 'sky.request' || type == 'upcoming.scene.request':
        cancel();
        _requestId = id;
        final eventScene = _eventScene = type == 'upcoming.scene.request';
        var delivered = false;
        _subscription = _repository
            .read(atUtcMs: atUtcMs, includeTimeline: includeTimeline)
            .listen(
              (samples) {
                delivered = true;
                unawaited(_reply(id, eventScene, samples));
              },
              onError: (Object _) {
                delivered = true;
                unawaited(_reply(id, eventScene, null));
              },
              onDone: () {
                if (!delivered) unawaited(_reply(id, eventScene, null));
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

  Future<void> _reply(
    int id,
    bool eventScene,
    List<FilmSkySample>? samples,
  ) async {
    if (_requestId != id || _eventScene != eventScene) return;
    final data = jsonEncode(samples?.map(filmSkySampleJson).toList());
    final method = eventScene ? 'receiveUpcomingScene' : 'receiveSky';
    try {
      await runJavaScript(
        'window.AstaraFilm?.$method?.($id, JSON.parse(${jsonEncode(data)}));',
      );
    } on PlatformException {
      // The retained WebView can close while a sample is in flight.
    }
  }
}

Map<String, Object> filmSkySampleJson(FilmSkySample sample) => {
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
};
