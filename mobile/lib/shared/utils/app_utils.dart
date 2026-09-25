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

  static ({String visible, String? blurred}) splitFromStrongBlockOfMarkdown(
    String markdown, {
    required int occurrence,
  }) {
    // Match một paragraph chỉ chứa **bold text**.
    final regex = RegExp(r'^[ \t]*\*\*[^\r\n]+\*\*[ \t]*$', multiLine: true);

    final matches = regex.allMatches(markdown).toList();

    if (matches.length < occurrence) {
      return (visible: markdown, blurred: null);
    }

    final splitIndex = matches[occurrence - 1].end;

    return (
      visible: markdown.substring(0, splitIndex).trimRight(),
      blurred: markdown.substring(splitIndex).trimLeft(),
    );
  }
}
