import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/shared/utils/date_time_formatters.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUtils {
  AppUtils._();

  String _appVersion = '';

  static final AppUtils instance = AppUtils._();

  static String get appVersion => instance._appVersion;

  static set appVersion(String value) => instance._appVersion = value;

  static Future<void> openUrl(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  static String formatFreeSwapRemaining(
    Duration duration,
    AppLocalizations l10n,
  ) {
    if (duration <= Duration.zero) {
      return '00:00:00';
    }

    final days = duration.inDays;

    if (days >= 1) {
      final hours = duration.inHours.remainder(24);

      final daysText = l10n.freeSwapRemainingDayCount(days);

      if (hours == 0) {
        return daysText;
      }

      return l10n.freeSwapRemainingDaysAndHours(
        daysText,
        l10n.freeSwapRemainingHourCount(hours),
      );
    }

    return duration.toHHMMSS;
  }
}
