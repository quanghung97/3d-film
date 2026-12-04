import 'package:astara/domain/astrology/entities/astrology_planet.dart';

/// One body in the geocentric ecliptic frame, with the Lahiri zodiac.
final class FilmSkyBody {
  const FilmSkyBody({
    required this.planet,
    required this.longitudeDeg,
    required this.latitudeDeg,
    required this.distanceAu,
    required this.longitudeSpeedDegPerDay,
  });

  final AstrologyPlanet planet;
  final double longitudeDeg;
  final double latitudeDeg;
  final double distanceAu;
  final double longitudeSpeedDegPerDay;
}

final class FilmSkySample {
  const FilmSkySample({required this.utcMs, required this.bodies});

  final int utcMs;
  final List<FilmSkyBody> bodies;
}
