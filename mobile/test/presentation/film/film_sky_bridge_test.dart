import 'dart:async';

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/presentation/film/film_sky_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('cancels stale Film requests and sends only the current sample', (
    tester,
  ) async {
    final repository = _Repository();
    final replies = <String>[];
    final bridge = FilmSkyBridge(
      repository,
      runJavaScript: (script) async => replies.add(script),
    );
    addTearDown(bridge.cancel);

    expect(bridge.handleMessage({'type': 'narration.prepare'}), isFalse);
    expect(bridge.handleMessage(_request(1, 1000)), isTrue);
    expect(bridge.handleMessage(_request(2, 2000)), isTrue);
    expect(
      bridge.handleMessage({'type': 'sky.cancel', 'requestId': 1}),
      isTrue,
    );
    repository.controllers[0].add(_samples);
    repository.controllers[1].add(_samples);
    await tester.pump();
    expect(repository.cancelled, [0]);
    expect(replies, hasLength(1));
    expect(replies.single, contains('receiveSky?.(2'));
    expect(replies.single, contains('longitudeSpeedDegPerDay'));
    expect(replies.single, contains('Moon'));

    bridge.handleMessage(_request(3, 3000));
    expect(
      bridge.handleMessage({'type': 'sky.cancel', 'requestId': 3}),
      isTrue,
    );
    repository.controllers.last.add(_samples);
    await tester.pump();
    expect(repository.cancelled, [0, 1, 2]);
    expect(replies, hasLength(1));
  });

  testWidgets('reports repository failure with a null batch for retry', (
    tester,
  ) async {
    final repository = _Repository();
    final replies = <String>[];
    final bridge = FilmSkyBridge(
      repository,
      runJavaScript: (script) async => replies.add(script),
    );
    addTearDown(bridge.cancel);
    bridge.handleMessage(_request(1, 1000));
    repository.controllers.single.addError(StateError('offline'));
    await tester.pump();
    expect(replies.single, contains('receiveSky?.(1, JSON.parse("null"))'));
  });
}

Map<String, Object> _request(int id, int utcMs) => {
  'type': 'sky.request',
  'requestId': id,
  'atUtcMs': utcMs,
  'includeTimeline': true,
};

const _samples = [
  FilmSkySample(
    utcMs: 2000,
    bodies: [
      FilmSkyBody(
        planet: AstrologyPlanet.moon,
        longitudeDeg: 120,
        latitudeDeg: -1,
        distanceAu: 0.003,
        longitudeSpeedDegPerDay: 12,
      ),
    ],
  ),
];

final class _Repository implements IFilmSkyRepository {
  final controllers = <StreamController<List<FilmSkySample>>>[];
  final cancelled = <int>[];

  @override
  Stream<List<FilmSkySample>> read({
    required int atUtcMs,
    required bool includeTimeline,
  }) {
    final index = controllers.length;
    final controller = StreamController<List<FilmSkySample>>(
      onCancel: () => cancelled.add(index),
    );
    controllers.add(controller);
    return controller.stream;
  }
}
