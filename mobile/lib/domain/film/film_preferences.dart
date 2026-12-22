/// Visual palettes for the 3D chart lines. The enum names are stable IDs.
enum FilmLineStyle { green, blue, white, pink }

/// A named narrator within a Film language.
final class FilmReadingVoice {
  const FilmReadingVoice._(
    this.name,
    this.locale,
    this.displayName, [
    this.speaker,
  ]) : deviceLocale = null,
       deviceIdentifier = null;

  const FilmReadingVoice.device({
    required this.name,
    required this.locale,
    required this.displayName,
    required this.deviceLocale,
    this.deviceIdentifier,
  }) : speaker = null;

  static const vi = FilmReadingVoice._('vi', 'vi', 'Quỳnh Anh');
  static const es = FilmReadingVoice._('es', 'es', 'Alex');
  static const en = FilmReadingVoice._('en', 'en', 'Eleanor');
  static const fr = FilmReadingVoice._('fr', 'fr', 'Siwis');
  static const ja = FilmReadingVoice._('ja', 'ja', 'F2');
  static const ko = FilmReadingVoice._('ko', 'ko', 'Ppaso');
  static const zh = FilmReadingVoice._('zh', 'zh', 'Chaowen');
  static const values = [
    vi,
    FilmReadingVoice._('vi-mai-anh', 'vi', 'Mai Anh', 0),
    FilmReadingVoice._('vi-truc-ly', 'vi', 'Trúc Ly', 2),
    es,
    en,
    // Keep saved narrator IDs while mapping the English slots to Kitten voices.
    FilmReadingVoice._('en-isabella', 'en', 'Iris', 1),
    FilmReadingVoice._('en-puck', 'en', 'Vincent', 2),
    fr,
    ja,
    FilmReadingVoice._('ja-m2', 'ja', 'M2', 1),
    ko,
    zh,
  ];

  static FilmReadingVoice defaultFor(String locale) =>
      values.firstWhere((voice) => voice.locale == locale);

  final String name;
  final String locale;
  final String displayName;
  final int? speaker;
  final String? deviceLocale;
  final String? deviceIdentifier;

  bool get usesDevice => deviceLocale != null;
}
