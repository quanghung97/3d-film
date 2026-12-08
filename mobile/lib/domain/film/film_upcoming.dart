import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/transit/entities/transit_event_topic.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:json_annotation/json_annotation.dart';

@JsonEnum(valueField: 'wireValue')
enum FilmUpcomingEventType {
  ingress('Ingress'),
  stationRetrograde('Station Retrograde'),
  stationDirect('Station Direct'),
  combustEntry('Combust_Entry'),
  combustExit('Combust_Exit'),
  newMoon('New_Moon'),
  fullMoon('Full_Moon'),
  solarEclipse('Solar_Eclipse'),
  lunarEclipse('Lunar_Eclipse'),
  aspect('aspect'),
  unknown('unknown');

  const FilmUpcomingEventType(this.wireValue);
  final String wireValue;
}

@JsonEnum(valueField: 'wireValue')
enum FilmEclipseSubtype {
  total('Total'),
  partial('Partial'),
  annular('Annular'),
  hybrid('Hybrid'),
  unknown('unknown');

  const FilmEclipseSubtype(this.wireValue);
  final String wireValue;
}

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
    this.timing,
    this.entryAtUtc,
    this.exactAtUtc,
    this.exitAtUtc,
    this.eventType,
    this.house,
    this.scene,
  });

  final String id;
  final String masterTitle;
  final DateTime sortAtUtc;
  final List<TransitEventTopic> topics;
  final UpcomingTransitTiming? timing;

  // Card milestones shown in the detail, independent of scene samples.
  final DateTime? entryAtUtc;
  final DateTime? exactAtUtc;
  final DateTime? exitAtUtc;

  final FilmUpcomingEventType? eventType;
  final int? house;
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
    this.fromSign,
    this.toSign,
    this.eclipseSubtype,
    this.combustDirectOrbDeg,
    this.combustRetrogradeOrbDeg,
  });

  final List<AstrologyPlanet> bodyIds;
  final DateTime? eventAtUtc;
  final DateTime? entryAtUtc;
  final DateTime? exactAtUtc;
  final DateTime? exitAtUtc;
  final FilmUpcomingAspect? aspect;
  final ZodiacSign? fromSign;
  final ZodiacSign? toSign;
  final FilmEclipseSubtype? eclipseSubtype;
  final double? combustDirectOrbDeg;
  final double? combustRetrogradeOrbDeg;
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
