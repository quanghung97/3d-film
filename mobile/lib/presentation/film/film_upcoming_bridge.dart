import 'dart:async';
import 'dart:convert';

import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/presentation/film/model/film_chart_payload.dart';
import 'package:astara/presentation/film/film_sky_bridge.dart';
import 'package:flutter/services.dart';

/// Loads the deck and exact anchor for the Upcoming panel in the retained WebView.
final class FilmUpcomingBridge {
  FilmUpcomingBridge(this._repository, {required this.runJavaScript});

  final IFilmUpcomingRepository _repository;
  final Future<void> Function(String script) runJavaScript;
  StreamSubscription<FilmUpcoming>? _subscription;
  int? _requestId;
  FilmUpcoming? _deck;

  bool handleMessage(Map<String, dynamic> message) {
    switch (message) {
      case {'type': 'upcoming.cancel', 'requestId': final int id}:
        if (id == _requestId) _cancelRequest();
        return true;
      case {
        'type': 'upcoming.request',
        'requestId': final int id,
        'atUtcMs': final int atUtcMs,
        'language': final String language,
      }:
        _cancelRequest();
        _requestId = id;
        var delivered = false;
        _subscription = _repository
            .read(atUtcMs: atUtcMs, language: language)
            .listen(
              (deck) {
                delivered = true;
                unawaited(_reply(id, deck));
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

  /// Resolves the Core question against the deck currently displayed in Film.
  ({FilmUpcomingCard card, TransitEventTopic topic})? questionTopic({
    required int atUtcMs,
    required String eventId,
    required String topicId,
  }) {
    final deck = _deck;
    if (deck == null || deck.sky.utcMs != atUtcMs) return null;
    final card = deck.cards.where((card) => card.id == eventId).firstOrNull;
    final topic = card?.topics
        .where((topic) => topic.topicId == topicId)
        .firstOrNull;
    if (card == null || topic == null || topic.chatQuestion.trim().isEmpty) {
      return null;
    }
    return (card: card, topic: topic);
  }

  void cancel() {
    _deck = null;
    _cancelRequest();
  }

  void _cancelRequest() {
    _requestId = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  Future<void> _reply(int id, FilmUpcoming? deck) async {
    if (_requestId != id) return;
    if (deck != null) _deck = deck;
    final payload = jsonEncode(
      deck == null
          ? null
          : {
              'sky': filmSkySampleJson(deck.sky),
              'cards': [
                for (final card in deck.cards)
                  {
                    'id': card.id,
                    'masterTitle': card.masterTitle,
                    'sortAtUtc': card.sortAtUtc.toUtc().toIso8601String(),
                    'timing': ?switch (card.timing) {
                      UpcomingTransitTiming.justHappened => 'just_happened',
                      UpcomingTransitTiming.ongoing => 'ongoing',
                      UpcomingTransitTiming.future => 'future',
                      UpcomingTransitTiming.unknown || null => null,
                    },
                    'milestones': {
                      'entryAtUtc': ?card.entryAtUtc?.toUtc().toIso8601String(),
                      'exactAtUtc': ?card.exactAtUtc?.toUtc().toIso8601String(),
                      'exitAtUtc': ?card.exitAtUtc?.toUtc().toIso8601String(),
                    },
                    'eventType': ?card.eventType?.wireValue,
                    'house': ?card.house,
                    'topics': [
                      for (final topic in card.topics)
                        {
                          'topicId': topic.topicId,
                          'label': topic.label,
                          'title': topic.title,
                          'narrative': topic.narrative,
                          'canAsk': topic.chatQuestion.trim().isNotEmpty,
                        },
                    ],
                    if (card.scene case final scene?)
                      'scene': _sceneJson(scene),
                  },
              ],
            },
    );
    try {
      await runJavaScript(
        'window.AstaraFilm?.receiveUpcoming?.($id, JSON.parse(${jsonEncode(payload)}));',
      );
    } on PlatformException {
      // The retained WebView can close while the deck is in flight.
    }
  }

  Map<String, Object?> _sceneJson(FilmUpcomingScene scene) => {
    'bodyIds': scene.bodyIds.map((body) => body.wireValue).toList(),
    'eventAtUtc': scene.eventAtUtc?.toUtc().toIso8601String(),
    'entryAtUtc': scene.entryAtUtc?.toUtc().toIso8601String(),
    'exactAtUtc': scene.exactAtUtc?.toUtc().toIso8601String(),
    'exitAtUtc': scene.exitAtUtc?.toUtc().toIso8601String(),
    'fromSign': ?filmSignWireValue(scene.fromSign),
    'toSign': ?filmSignWireValue(scene.toSign),
    if (scene.eclipseSubtype case final subtype?
        when subtype != FilmEclipseSubtype.unknown)
      'eclipseSubtype': subtype.wireValue,
    'combustDirectOrbDeg': ?scene.combustDirectOrbDeg,
    'combustRetrogradeOrbDeg': ?scene.combustRetrogradeOrbDeg,
    if (scene.aspect case final aspect?)
      'aspect': {
        'actorBodyId': aspect.actorBodyId.wireValue,
        'targetBodyId': aspect.targetBodyId.wireValue,
        'aspectHouse': aspect.aspectHouse,
        'aspectType': aspect.aspectType,
        'targetAngleDeg': aspect.targetAngleDeg,
      },
  };
}
