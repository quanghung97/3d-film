import 'package:astara/domain/film/film_locale.dart';
import 'package:astara/domain/film/film_preferences.dart';
import 'package:flutter/services.dart';

const _speech = MethodChannel('flutter_tts');

/// Complements the offline pack with distinct narrators available on the device.
Future<List<FilmReadingVoice>> filmVoiceOptions(
  String locale, {
  String? preferredVoice,
}) async {
  final voices = FilmReadingVoice.values
      .where((voice) => voice.locale == locale)
      .toList();
  if (voices.length >= 2) return voices;

  try {
    // FlutterTts() installs a callback handler on this channel. Query the same
    // method without replacing the active narrator's synthesis callbacks.
    final entries = await _speech
        .invokeListMethod<Object?>('getVoices')
        .timeout(const Duration(seconds: 3));
    if (entries == null) return voices;
    final candidates = <FilmReadingVoice>[];
    for (final entry in entries.whereType<Map>()) {
      if (entry case {'name': final String name, 'locale': final String tag}
          when name.trim().isNotEmpty &&
              supportedFilmLocale(tag) == locale &&
              entry['network_required'] != '1' &&
              !((entry['features'] as String?)
                      ?.split('\t')
                      .contains('notInstalled') ??
                  false)) {
        final identifier = entry['identifier'] as String?;
        candidates.add(
          FilmReadingVoice.device(
            name: 'device:${identifier ?? '$tag:$name'}',
            locale: locale,
            displayName: name,
            deviceLocale: tag,
            deviceIdentifier: identifier,
          ),
        );
      }
    }
    final preferredTag = filmVoiceLocale(locale);
    candidates.sort((a, b) {
      if (a.name == preferredVoice && b.name != preferredVoice) return -1;
      if (b.name == preferredVoice && a.name != preferredVoice) return 1;
      final aPreferred = a.deviceLocale == preferredTag;
      final bPreferred = b.deviceLocale == preferredTag;
      if (aPreferred != bPreferred) return aPreferred ? -1 : 1;
      final byName = a.displayName.compareTo(b.displayName);
      return byName != 0 ? byName : a.name.compareTo(b.name);
    });
    final seen = voices.map((voice) => voice.displayName.toLowerCase()).toSet();
    voices.addAll(
      candidates
          .where((voice) => seen.add(voice.displayName.toLowerCase()))
          .take(3 - voices.length),
    );
  } on Exception {
    // The verified pack remains selectable when device voices are unavailable.
  }
  return voices;
}
