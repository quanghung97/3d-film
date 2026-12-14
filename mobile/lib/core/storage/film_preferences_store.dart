import 'package:astara/domain/film/film_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores presentation preferences per account on this device.
class FilmPreferencesStore {
  FilmPreferencesStore(this.userId);

  final String userId;
  late final _preferences = SharedPreferencesAsync();

  Future<String?> readVoice(String locale) =>
      _preferences.getString('film.narrator.$userId.$locale');

  Future<FilmLineStyle> readStyle() async {
    final value = await _preferences.getString('film.lineStyle.$userId');
    return FilmLineStyle.values
            .where((style) => style.name == value)
            .firstOrNull ??
        FilmLineStyle.blue;
  }

  Future<void> saveVoice(FilmReadingVoice voice) => _preferences.setString(
    'film.narrator.$userId.${voice.locale}',
    voice.name,
  );

  Future<void> saveStyle(FilmLineStyle style) =>
      _preferences.setString('film.lineStyle.$userId', style.name);
}
