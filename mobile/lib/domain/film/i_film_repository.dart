import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/film/film_manifest.dart';

abstract interface class IFilmRepository {
  /// Delivers one committed Film in [locale], or in English if generation in
  /// the requested language fails or never finishes.
  ///
  /// An explicit [retry] can restart a failed English fallback once.
  /// Cancelling the subscription stops polling, including any fallback.
  Stream<FilmManifest> watch({
    required AstrologyMode mode,
    required String locale,
    bool retry = false,
  });
}
