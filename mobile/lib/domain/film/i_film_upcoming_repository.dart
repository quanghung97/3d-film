import 'package:astara/domain/film/film_upcoming.dart';

abstract interface class IFilmUpcomingRepository {
  Stream<FilmUpcoming> read({required int atUtcMs, required String language});
}
