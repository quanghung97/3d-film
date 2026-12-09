import 'package:astara/domain/film/film_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores presentation preferences per account on this device.
class FilmPreferencesStore {
  FilmPreferencesStore(this.userId);

  final String userId;
  late final _preferences = SharedPreferencesAsync();

  Future<FilmReadingVoice?> readVoice() async {
    final value = await _preferences.getString('film.voice.$userId');
    return FilmReadingVoice.values
        .where((voice) => voice.name == value)
        .firstOrNull;
  }

  Future<FilmLineStyle> readStyle() async {
    final value = await _preferences.getString('film.lineStyle.$userId');
    return FilmLineStyle.values
            .where((style) => style.name == value)
            .firstOrNull ??
        FilmLineStyle.blue;
  }

  Future<void> saveVoice(FilmReadingVoice voice) =>
      _preferences.setString('film.voice.$userId', voice.name);

  Future<void> saveStyle(FilmLineStyle style) =>
      _preferences.setString('film.lineStyle.$userId', style.name);
}
