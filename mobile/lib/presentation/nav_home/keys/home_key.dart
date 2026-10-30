import 'package:flutter/foundation.dart';

/// Test keys for the Home screen.
abstract final class HomeKey {
  /// The Home shell scaffold.
  static const screen = ValueKey<String>('home.screen');

  /// The onboarding image used as the Home background.
  static const background = ValueKey<String>('home.background');

  /// Render boundary used by the Home refresh evidence harness.
  static const upcomingEvidenceBoundary = ValueKey<String>(
    'home.upcomingEvidenceBoundary',
  );
  
  /// The page view containing the five home destinations.
  static const content = ValueKey<String>('home.content');

  /// The clip that confines Home's changing backdrop to the Home page.
  static const transitOrbitBackdropClip = ValueKey<String>(
    'home.transitOrbitBackdropClip',
  );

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

  /// The opened transit's parchment detail sheet and Markdown description.
  static const transitDetailSheet = ValueKey<String>('home.transitDetailSheet');
  static const transitDetailParchment = ValueKey<String>(
    'home.transitDetailParchment',
  );
  static const transitDetailClose = ValueKey<String>('home.transitDetailClose');
  static const transitDetailScrollable = ValueKey<String>(
    'home.transitDetailScrollable',
  );
  static const transitDetailTitle = ValueKey<String>('home.transitDetailTitle');
  static const transitDetailTiming = ValueKey<String>(
    'home.transitDetailTiming',
  );
  static const transitDetailDescription = ValueKey<String>(
    'home.transitDetailDescription',
  );

  /// One placeholder row shown while the transit feed is still loading,
  /// addressed by its position in the placeholder list.
  static ValueKey<String> transitCardPlaceholder(int index) =>
      ValueKey<String>('home.transitCardPlaceholder.$index');

  /// The transit orbit's swipe surface; vertical drags move between sections.
  static const transitOrbit = ValueKey<String>('home.transitOrbit');
  static const transitOrbitSemantics = ValueKey<String>(
    'home.transitOrbitSemantics',
  );

  /// The skeleton filling the orbit area while the upcoming transits load
  /// for the first time.
  static const transitOrbitLoading = ValueKey<String>(
    'home.transitOrbitLoading',
  );

  /// The skeleton's planet, where the focused transit's planet lands.
  static const transitOrbitSkeletonPlanet = ValueKey<String>(
    'home.transitOrbitSkeletonPlanet',
  );

  /// The skeleton's focused date, where the focused transit's month lands.
  static const transitOrbitSkeletonDate = ValueKey<String>(
    'home.transitOrbitSkeletonDate',
  );

  /// The skeleton's focused headline, where the focused transit's title
  /// lands.
  static const transitOrbitSkeletonTitle = ValueKey<String>(
    'home.transitOrbitSkeletonTitle',
  );

  /// What the orbit area says instead of the orbit: that the next three
  /// months hold no transits, or that loading them failed.
  static const transitOrbitStatusMessage = ValueKey<String>(
    'home.transitOrbitStatusMessage',
  );

  /// Reloads the upcoming transits after a failed load.
  static const transitOrbitRetryButton = ValueKey<String>(
    'home.transitOrbitRetryButton',
  );

  /// The full-bleed backdrop behind Home that follows the focused planet.
  static const transitOrbitBackdrop = ValueKey<String>(
    'home.transitOrbitBackdrop',
  );

  /// The tinted planet layer of the backdrop — absent while the Moon, which
  /// keeps the untinted night sky, is in focus.
  static const transitOrbitBackdropTint = ValueKey<String>(
    'home.transitOrbitBackdropTint',
  );

  /// The planet artwork inside the orbit, addressed by `AstrologyPlanet.name`.
  static ValueKey<String> transitOrbitPlanet(String planet) =>
      ValueKey<String>('home.transitOrbitPlanet.$planet');

  /// One orbit section, addressed by its stable section id; tapping opens
  /// its detail directly.
  static ValueKey<String> transitOrbitSection(String id) =>
      ValueKey<String>('home.transitOrbitSection.$id');

  /// A section's month line, e.g. "Mar" or "Nov - Dec".
  static ValueKey<String> transitOrbitSectionMonth(String id) =>
      ValueKey<String>('home.transitOrbitSectionMonth.$id');

  /// A section's day-range line under the month, e.g. "12-23".
  static ValueKey<String> transitOrbitSectionDays(String id) =>
      ValueKey<String>('home.transitOrbitSectionDays.$id');

  /// The date label and its frame, shared with the detail date chip.
  static ValueKey<String> transitOrbitSectionDateHero(String id) =>
      ValueKey<String>('home.transitOrbitSectionDateHero.$id');

  /// A section's headline.
  static ValueKey<String> transitOrbitSectionTitle(String id) =>
      ValueKey<String>('home.transitOrbitSectionTitle.$id');

  /// A section's localized timing badge beside its date or previous title.
  static ValueKey<String> transitOrbitSectionTiming(String id) =>
      ValueKey<String>('home.transitOrbitSectionTiming.$id');

  static ValueKey<String> transitOrbitSectionTimingBackground(String id) =>
      ValueKey<String>('home.transitOrbitSectionTimingBackground.$id');

  /// The timing badge shared with a transit's detail countdown.
  static ValueKey<String> transitOrbitSectionCountdownHero(String id) =>
      ValueKey<String>('home.transitOrbitSectionCountdownHero.$id');

  /// A section's reading, hidden in the compact previous-section slot.
  static ValueKey<String> transitOrbitSectionDescription(String id) =>
      ValueKey<String>('home.transitOrbitSectionDescription.$id');

  /// The focused section's "View detail" link.
  static ValueKey<String> transitOrbitViewDetail(String id) =>
      ValueKey<String>('home.transitOrbitViewDetail.$id');

  /// The focused section's "Ask about this transit" link.
  static ValueKey<String> transitOrbitAsk(String id) =>
      ValueKey<String>('home.transitOrbitAsk.$id');

  /// A transit's detail screen, opened from its orbit "View detail" link.
  static const transitOrbitDetail = ValueKey<String>('home.transitOrbitDetail');
  static const transitOrbitDetailBack = ValueKey<String>(
    'home.transitOrbitDetailBack',
  );

  /// The detail dismiss control's chevron orientation.
  static const transitOrbitDetailChevron = ValueKey<String>(
    'home.transitOrbitDetailChevron',
  );

  /// The "Period" tag in the detail's top bar.
  static const transitOrbitDetailPeriod = ValueKey<String>(
    'home.transitOrbitDetailPeriod',
  );

  /// The planet artwork in the detail's top corner, addressed by
  /// `AstrologyPlanet.name`.
  static ValueKey<String> transitOrbitDetailPlanet(String planet) =>
      ValueKey<String>('home.transitOrbitDetailPlanet.$planet');

  /// The curved Rahu flight renderer, absent at raw-image endpoints.
  static const transitRahuSphere = ValueKey<String>('home.transitRahuSphere');
  static const transitRahuPreparationError = ValueKey<String>(
    'home.transitRahuPreparationError',
  );

  static ValueKey<String> transitOrbitDetailPlanetTransform(String planet) =>
      ValueKey<String>('home.transitOrbitDetailPlanetTransform.$planet');

  /// The detail's date chip, and its month and day lines.
  static const transitOrbitDetailDate = ValueKey<String>(
    'home.transitOrbitDetailDate',
  );
  static const transitOrbitDetailDateHero = ValueKey<String>(
    'home.transitOrbitDetailDateHero',
  );
  static const transitOrbitDetailMonth = ValueKey<String>(
    'home.transitOrbitDetailMonth',
  );
  static const transitOrbitDetailDays = ValueKey<String>(
    'home.transitOrbitDetailDays',
  );

  /// The countdown beside the date chip: days until the transit, then its
  /// time once the day has come.
  static const transitOrbitDetailCountdown = ValueKey<String>(
    'home.transitOrbitDetailCountdown',
  );
  static const transitOrbitDetailCountdownHero = ValueKey<String>(
    'home.transitOrbitDetailCountdownHero',
  );
  static const transitOrbitDetailTitle = ValueKey<String>(
    'home.transitOrbitDetailTitle',
  );
  static const transitOrbitDetailScrollable = ValueKey<String>(
    'home.transitOrbitDetailScrollable',
  );
  static const transitOrbitDetailDescription = ValueKey<String>(
    'home.transitOrbitDetailDescription',
  );
  static const transitOrbitDetailAstroNoteTitle = ValueKey<String>(
    'home.transitOrbitDetailAstroNoteTitle',
  );
  static const transitOrbitDetailAstroNote = ValueKey<String>(
    'home.transitOrbitDetailAstroNote',
  );
  static const transitOrbitDetailChartTitle = ValueKey<String>(
    'home.transitOrbitDetailChartTitle',
  );
  static const transitOrbitDetailChartFacts = ValueKey<String>(
    'home.transitOrbitDetailChartFacts',
  );
  static const transitOrbitDetailChartPeriods = ValueKey<String>(
    'home.transitOrbitDetailChartPeriods',
  );
  static const transitOrbitDetailChartMatches = ValueKey<String>(
    'home.transitOrbitDetailChartMatches',
  );
  static const transitOrbitDetailChartHouseThemes = ValueKey<String>(
    'home.transitOrbitDetailChartHouseThemes',
  );

  /// The detail's entry, exact and exit milestone boxes.
  static const transitOrbitDetailEntry = ValueKey<String>(
    'home.transitOrbitDetailEntry',
  );
  static const transitOrbitDetailExact = ValueKey<String>(
    'home.transitOrbitDetailExact',
  );
  static const transitOrbitDetailExit = ValueKey<String>(
    'home.transitOrbitDetailExit',
  );
  static const transitOrbitDetailAskTitle = ValueKey<String>(
    'home.transitOrbitDetailAskTitle',
  );
  static const transitOrbitDetailAskOrnament = ValueKey<String>(
    'home.transitOrbitDetailAskOrnament',
  );
  static const transitOrbitDetailAskQuestion = ValueKey<String>(
    'home.transitOrbitDetailAskQuestion',
  );

  static ValueKey<String> transitOrbitDetailSuggestion(String question) =>
      ValueKey<String>('home.transitOrbitDetailSuggestion.$question');

  static ValueKey<String> transitOrbitDetailSuggestionText(String question) =>
      ValueKey<String>('home.transitOrbitDetailSuggestionText.$question');

  /// The detail's suggested-question action.
  static const transitOrbitDetailAsk = ValueKey<String>(
    'home.transitOrbitDetailAsk',
  );

  /// The toolbar over text selected in the detail, and its actions.
  static const transitOrbitDetailSelectionToolbar = ValueKey<String>(
    'home.transitOrbitDetailSelectionToolbar',
  );
  static const transitOrbitDetailSelectionAsk = ValueKey<String>(
    'home.transitOrbitDetailSelectionAsk',
  );
  static const transitOrbitDetailSelectionCopy = ValueKey<String>(
    'home.transitOrbitDetailSelectionCopy',
  );

  //* Life map Tab keys.
  static const overviewTab = ValueKey<String>('home.lifeMap.overviewTab');
}
