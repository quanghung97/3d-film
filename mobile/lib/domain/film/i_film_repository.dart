import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/film/film_manifest.dart';

abstract interface class IFilmRepository {
  /// Delivers one committed Film in the requested [locale].
  ///
  /// An explicit [retry] can restart a failed Film in the same language.
  /// Cancelling the subscription stops polling.
  Stream<FilmManifest> watch({
    required AstrologyMode mode,
    required String locale,
    bool retry = false,
  });
}
