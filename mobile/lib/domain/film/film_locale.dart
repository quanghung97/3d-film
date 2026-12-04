const _voiceLocales = {
  'en': 'en-US',
  'es': 'es-ES',
  'fr': 'fr-FR',
  'ja': 'ja-JP',
  'ko': 'ko-KR',
  'vi': 'vi-VN',
  'zh': 'zh-CN',
};

/// Returns a supported Film language for a locale tag.
String? supportedFilmLocale(String locale) {
  final base = locale.trim().toLowerCase().split(RegExp('[-_]')).first;
  return _voiceLocales.containsKey(base) ? base : null;
}

/// Resolves the Film language independently of the app's wider locale list.
String normalizeFilmLocale(String locale) =>
    supportedFilmLocale(locale) ?? 'en';

/// Locale tag passed to the device's speech synthesis service.
String filmVoiceLocale(String locale) =>
    _voiceLocales[normalizeFilmLocale(locale)]!;
