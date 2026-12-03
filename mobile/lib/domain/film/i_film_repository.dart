import 'package:astara/domain/film/film_manifest.dart';

abstract interface class IFilmRepository {
  /// Delivers one committed film. Cancelling the subscription stops polling.
  Stream<FilmManifest> watch({required String locale, bool retry = false});
}
