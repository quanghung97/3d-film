import 'package:lifelight/l10n/app_localizations.dart';

/// Formats a sealed reply's relative timestamp for the notification card.
class NotificationTurnTimestampMapper {
  const NotificationTurnTimestampMapper._();

  static String fromTimestamp(DateTime timestamp, AppLocalizations l10n) {
    final elapsed = DateTime.now().difference(timestamp.toLocal());
    if (elapsed.inMinutes < 60) {
      final minutes = elapsed.inMinutes < 1 ? 1 : elapsed.inMinutes;
      return l10n.notificationElapsedMinutes(minutes);
    }
    if (elapsed.inHours < 24) {
      return l10n.notificationElapsedHours(elapsed.inHours);
    }

    if (elapsed.inDays < 7) {
      return l10n.notificationElapsedDays(elapsed.inDays);
    }
    if (elapsed.inDays < 30) {
      final weeks = (elapsed.inDays / 7).floor();
      return l10n.notificationElapsedWeeks(weeks);
    }
    if (elapsed.inDays < 365) {
      final months = (elapsed.inDays / 30).floor();
      return l10n.notificationElapsedMonths(months);
    }
    final years = (elapsed.inDays / 365).floor();
    return l10n.notificationElapsedYears(years);
  }
}
