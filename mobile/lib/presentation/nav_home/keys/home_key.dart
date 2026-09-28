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

  /// The Life Map CTA and chart-house glossary sheet.
  static const lifeMapCta = ValueKey<String>('home.lifeMap.cta');
  static const lifeMapTableSheet = ValueKey<String>('home.lifeMap.tableSheet');
  static const lifeMapTableClose = ValueKey<String>('home.lifeMap.tableClose');
  static const lifeMapTableBanner = ValueKey<String>(
    'home.lifeMap.tableBanner',
  );
  static const lifeMapTableScrollable = ValueKey<String>(
    'home.lifeMap.tableScrollable',
  );
  static const lifeMapTable = ValueKey<String>('home.lifeMap.table');
  static const lifeMapChartStatusMessage = ValueKey<String>(
    'home.lifeMap.chartStatusMessage',
  );
  static const lifeMapChartRetry = ValueKey<String>('home.lifeMap.chartRetry');
  static ValueKey<String> lifeMapHouse(int number) =>
      ValueKey<String>('home.lifeMap.house.$number');
  static ValueKey<String> lifeMapHouseName(int number) =>
      ValueKey<String>('home.lifeMap.houseName.$number');
  static ValueKey<String> lifeMapHouseThemes(int number) =>
      ValueKey<String>('home.lifeMap.houseThemes.$number');

  /// The rendered interpretation card in the Life Map tab.
  static const lifeMapDomainContent = ValueKey<String>(
    'home.lifeMap.domainContent',
  );

  /// The ribbon heading above the transit list.
  static const transitOverviewBanner = ValueKey<String>(
    'home.transitOverviewBanner',
  );

  /// Feedback shown when the transit feed is empty or fails.
  static const transitStatusMessage = ValueKey<String>(
    'home.transitStatusMessage',
  );

  /// Reloads the transit feed from its empty or failed state.
  static const transitRetryButton = ValueKey<String>('home.transitRetryButton');

  /// One transit card, addressed by its stable transit id.
  static ValueKey<String> transitCard(String id) =>
      ValueKey<String>('home.transitCard.$id');

  /// A transit card's headline, e.g. "Moon in Rohini".
  static ValueKey<String> transitCardTitle(String id) =>
      ValueKey<String>('home.transitCardTitle.$id');

  /// A transit card's interpretation line.
  static ValueKey<String> transitCardSubtitle(String id) =>
      ValueKey<String>('home.transitCardSubtitle.$id');

  /// A transit card's localized event occurrence time.
  static ValueKey<String> transitCardTiming(String id) =>
      ValueKey<String>('home.transitCardTiming.$id');

  /// One aspect row, addressed by `TransitAspect.identityKey` — the pair plus
  /// its exact time, since the same pair recurs across windows in the feed.
  static ValueKey<String> transitAspectCard(String identityKey) =>
      ValueKey<String>('home.transitAspectCard.$identityKey');

  /// An aspect card's headline, e.g. "Moon opposite Mercury".
  static ValueKey<String> transitAspectCardTitle(String identityKey) =>
      ValueKey<String>('home.transitAspectCardTitle.$identityKey');

  /// An aspect card's positions line.
  static ValueKey<String> transitAspectCardSubtitle(String identityKey) =>
      ValueKey<String>('home.transitAspectCardSubtitle.$identityKey');

  /// An aspect card's localized peak/exact time.
  static ValueKey<String> transitAspectCardTiming(String identityKey) =>
      ValueKey<String>('home.transitAspectCardTiming.$identityKey');

  /// The opened transit's parchment detail sheet and its text sections.
  static const transitDetailSheet = ValueKey<String>('home.transitDetailSheet');
  static const transitDetailClose = ValueKey<String>('home.transitDetailClose');
  static const transitDetailScrollable = ValueKey<String>(
    'home.transitDetailScrollable',
  );
  static const transitDetailTitle = ValueKey<String>('home.transitDetailTitle');
  static const transitDetailTiming = ValueKey<String>(
    'home.transitDetailTiming',
  );
  static const transitDetailSummary = ValueKey<String>(
    'home.transitDetailSummary',
  );
  static const transitDetailInterpretation = ValueKey<String>(
    'home.transitDetailInterpretation',
  );
  static const transitDetailGuidance = ValueKey<String>(
    'home.transitDetailGuidance',
  );
  static const transitDetailMethodNote = ValueKey<String>(
    'home.transitDetailMethodNote',
  );

  /// One placeholder row shown while the transit feed is still loading,
  /// addressed by its position in the placeholder list.
  static ValueKey<String> transitCardPlaceholder(int index) =>
      ValueKey<String>('home.transitCardPlaceholder.$index');

  /// The call-to-action that opens the birth-time rectification flow.
  static const rectificationCta = ValueKey<String>('home.rectificationCta');

  /// The toast shown when a subscriber taps the rectification CTA with
  /// their monthly allowance already spent — there is nowhere to send them,
  /// so they stay on Home and are told when it refills.
  static const rectificationQuotaToastMessage = ValueKey<String>(
    'home.rectificationQuotaToastMessage',
  );

  //* Life map Tab keys.
  static const overviewTab = ValueKey<String>('home.lifeMap.overviewTab');

  static ValueKey<String> lifeMapValues(String name) =>
      ValueKey<String>('home.lifeMap.${name}Tab');
}
