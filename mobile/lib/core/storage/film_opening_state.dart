import 'package:shared_preferences/shared_preferences.dart';

abstract final class FilmOpeningState {
  static const _initialOverviewPlayedKey = 'film.initialOverviewPlayed';
  static final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  static Future<bool> hasPlayedInitialOverview() async =>
      await _preferences.getBool(_initialOverviewPlayedKey) ?? false;

  static Future<void> markInitialOverviewPlayed() =>
      _preferences.setBool(_initialOverviewPlayedKey, true);

  static Future<void> clear() => _preferences.remove(_initialOverviewPlayedKey);
}
