import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/film_sky_ephemeris.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';

void mockFilmPreferences() {
  final oldPreferences = SharedPreferencesAsyncPlatform.instance;
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  addTearDown(() => SharedPreferencesAsyncPlatform.instance = oldPreferences);
}

final class InertFilmRepository implements IFilmRepository {
  @override
  Stream<FilmManifest> watch({
    required AstrologyMode mode,
    required String locale,
    bool retry = false,
  }) => const Stream.empty();
}

final class InertFilmSkyRepository implements IFilmSkyRepository {
  @override
  Stream<List<FilmSkySample>> read({
    required int atUtcMs,
    required bool includeTimeline,
  }) => const Stream.empty();
}

final class InertFilmUpcomingRepository implements IFilmUpcomingRepository {
  @override
  Stream<FilmUpcoming> read({required int atUtcMs, required String language}) =>
      const Stream.empty();
}
