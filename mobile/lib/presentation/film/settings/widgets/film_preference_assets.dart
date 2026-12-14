import 'package:astara/domain/film/film_preferences.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';

extension FilmVoiceArtwork on FilmReadingVoice {
  AssetGenImage get artwork =>
      AssetGenImage('assets/images/film_voice_$locale.webp');

  SvgGenImage get flag => switch (locale) {
    'es' => Assets.icons.flags.es,
    'fr' => Assets.icons.flags.fr,
    'ja' => Assets.icons.flags.jp,
    'ko' => Assets.icons.flags.kr,
    'vi' => Assets.icons.flags.vn,
    'zh' => Assets.icons.flags.cn,
    _ => Assets.icons.flags.us,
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
