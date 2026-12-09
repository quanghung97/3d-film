import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';

extension FilmVoiceArtwork on FilmReadingVoice {
  AssetGenImage get artwork =>
      AssetGenImage('assets/images/film_voice_$name.webp');

  SvgGenImage get flag => switch (this) {
    FilmReadingVoice.en => Assets.icons.flags.us,
    FilmReadingVoice.es => Assets.icons.flags.es,
    FilmReadingVoice.fr => Assets.icons.flags.fr,
    FilmReadingVoice.ja => Assets.icons.flags.jp,
    FilmReadingVoice.ko => Assets.icons.flags.kr,
    FilmReadingVoice.vi => Assets.icons.flags.vn,
    FilmReadingVoice.zh => Assets.icons.flags.cn,
  };
}

extension FilmLineArtwork on FilmLineStyle {
  AssetGenImage get artwork =>
      AssetGenImage('assets/images/film_line_$name.webp');

  String title(AppLocalizations l10n) => switch (this) {
    FilmLineStyle.green => l10n.filmLineGreen,
    FilmLineStyle.blue => l10n.filmLineBlue,
    FilmLineStyle.white => l10n.filmLineWhite,
    FilmLineStyle.pink => l10n.filmLinePink,
  };
}
