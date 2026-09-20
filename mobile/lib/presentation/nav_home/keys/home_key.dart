import 'package:flutter/foundation.dart';

/// Test keys for the Home screen.
abstract final class HomeKey {
  /// The Home shell scaffold.
  static const screen = ValueKey<String>('home.screen');

  /// The onboarding image used as the Home background.
  static const background = ValueKey<String>('home.background');

  /// The page view containing the five home destinations.
  static const content = ValueKey<String>('home.content');

  /// The button that opens the notification center from the Home header.
  static const notificationButton = ValueKey<String>('home.notificationButton');

  /// The unread marker shown on the notification button.
  static const notificationBadge = ValueKey<String>('home.notificationBadge');

  /// One page body, addressed by its stable destination name.
  static ValueKey<String> tabBody(String name) =>
      ValueKey<String>('home.tabBody.$name');

  /// The scrolling body of the Home tab.
  static const homeContent = ValueKey<String>('home.homeContent');

  /// The ribbon heading above the transit list.
  static const transitOverviewBanner = ValueKey<String>(
    'home.transitOverviewBanner',
  );

  /// One transit card, addressed by its stable transit id.
  static ValueKey<String> transitCard(String id) =>
      ValueKey<String>('home.transitCard.$id');

  /// A transit card's headline, e.g. "Moon in Rohini".
  static ValueKey<String> transitCardTitle(String id) =>
      ValueKey<String>('home.transitCardTitle.$id');

  /// A transit card's interpretation line.
  static ValueKey<String> transitCardSubtitle(String id) =>
      ValueKey<String>('home.transitCardSubtitle.$id');

  /// A transit card's trailing window, e.g. "Active next 14h".
  static ValueKey<String> transitCardTiming(String id) =>
      ValueKey<String>('home.transitCardTiming.$id');

  /// The call-to-action that opens the birth-time rectification flow.
  static const rectificationCta = ValueKey<String>('home.rectificationCta');

  /// The dialog shown when a subscriber taps the rectification CTA with
  /// their monthly allowance already spent — there is nowhere to send them,
  /// so they stay on Home and are told when it refills.
  static const rectificationQuotaDialog = ValueKey<String>(
    'home.rectificationQuotaDialog',
  );

  /// The quota dialog's body, which names the refill date.
  static const rectificationQuotaDialogMessage = ValueKey<String>(
    'home.rectificationQuotaDialogMessage',
  );

  /// The quota dialog's dismiss action.
  static const rectificationQuotaDialogDismiss = ValueKey<String>(
    'home.rectificationQuotaDialogDismiss',
  );
}
