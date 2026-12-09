/// Visual palettes for the 3D chart lines. The enum names are stable IDs.
enum FilmLineStyle { green, blue, white, pink }

/// Supported narration and subtitle languages in the order shown in Film.
enum FilmReadingVoice {
  vi('Trang'),
  es('Sara'),
  en('Riley'),
  fr('Siwis'),
  ja('F2'),
  ko('Ppaso'),
  zh('Chaowen');

  const FilmReadingVoice(this.displayName);
  final String displayName;
}
