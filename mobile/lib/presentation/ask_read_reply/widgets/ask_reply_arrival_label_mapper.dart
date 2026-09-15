import 'package:lifelight/l10n/app_localizations.dart';

/// Formats a reply arrival timestamp for the reader header.
class AskReplyArrivalLabelMapper {
  const AskReplyArrivalLabelMapper._();

  static String fromTimestamp(DateTime timestamp, AppLocalizations l10n) {
    final elapsed = DateTime.now().difference(timestamp.toLocal());
    if (elapsed.inMinutes < 60) {
      final minutes = elapsed.inMinutes < 1 ? 1 : elapsed.inMinutes;
      return l10n.askReadReplyArrivedMinutes(minutes);
    }
    if (elapsed.inHours < 24) {
      return l10n.askReadReplyArrivedHours(elapsed.inHours);
    }
    return l10n.askReadReplyArrivedDays(elapsed.inDays);
  }
}
