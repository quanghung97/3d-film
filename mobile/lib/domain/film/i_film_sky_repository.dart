import 'package:astara/domain/film/film_sky_ephemeris.dart';

abstract interface class IFilmSkyRepository {
  /// Reads one result. Cancelling the subscription cancels the HTTP request.
  Stream<List<FilmSkySample>> read({
    required int atUtcMs,
    required bool includeTimeline,
  });
}
