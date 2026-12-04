import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';

final class FilmUpcoming {
  const FilmUpcoming({required this.sky, required this.cards});

  final FilmSkySample sky;
  final List<FilmUpcomingCard> cards;
}

final class FilmUpcomingCard {
  const FilmUpcomingCard({
    required this.id,
    required this.masterTitle,
    required this.sortAtUtc,
    required this.topics,
    this.scene,
  });

  final String id;
  final String masterTitle;
  final DateTime sortAtUtc;
  final List<TransitEventTopic> topics;
  final FilmUpcomingScene? scene;
}

final class FilmUpcomingScene {
  const FilmUpcomingScene({
    required this.bodyIds,
    this.eventAtUtc,
    this.entryAtUtc,
    this.exactAtUtc,
    this.exitAtUtc,
    this.aspect,
  });

  final List<AstrologyPlanet> bodyIds;
  final DateTime? eventAtUtc;
  final DateTime? entryAtUtc;
  final DateTime? exactAtUtc;
  final DateTime? exitAtUtc;
  final FilmUpcomingAspect? aspect;
}

final class FilmUpcomingAspect {
  const FilmUpcomingAspect({
    required this.actorBodyId,
    required this.targetBodyId,
    required this.aspectHouse,
    required this.aspectType,
    required this.targetAngleDeg,
  });

  final AstrologyPlanet actorBodyId;
  final AstrologyPlanet targetBodyId;
  final int aspectHouse;
  final String aspectType;
  final double targetAngleDeg;
}
