import 'package:flutter/foundation.dart';

/// Stable selectors for the Synastry tab, profile form and letters.
abstract final class SynastryKey {
  static ValueKey<String> loadingCard(int index) =>
      ValueKey<String>('synastry.loadingCard.$index');

  static const screen = ValueKey<String>('synastry.screen');
  static const captureBoundary = ValueKey<String>('synastry.captureBoundary');

  /// Closes Synastry back to the Chart tab it was opened from.
  static const backButton = ValueKey<String>('synastry.backButton');
  static const loading = ValueKey<String>('synastry.loading');
  static const emptyProfiles = ValueKey<String>('synastry.emptyProfiles');
  static const addProfile = ValueKey<String>('synastry.addProfile');
  static const submit = ValueKey<String>('synastry.submit');
  static const pending = ValueKey<String>('synastry.pending');
  static const error = ValueKey<String>('synastry.error');
  static const rangeDropdown = ValueKey<String>('synastry.rangeDropdown');
  static const profileSheet = ValueKey<String>('synastry.profileSheet');
  static const profileName = ValueKey<String>('synastry.profileName');
  static const profileBirthDate = ValueKey<String>('synastry.profileBirthDate');
  static const profileBirthTime = ValueKey<String>('synastry.profileBirthTime');
  static const profileTimeSave = ValueKey<String>('synastry.profileTimeSave');
  static const profileBirthCity = ValueKey<String>('synastry.profileBirthCity');
  static const profileRange = ValueKey<String>('synastry.profileRange');

  /// One relationship-goal chip in the create-partner sheet. Distinct from
  /// [intent], which keys the tab's own chips, so both can be mounted.
  static ValueKey<String> profileIntent(String intent) =>
      ValueKey<String>('synastry.profileIntent.$intent');
  static const saveProfile = ValueKey<String>('synastry.saveProfile');
  static const addressResults = ValueKey<String>('synastry.addressResults');
  static const addressResultList = ValueKey<String>(
    'synastry.addressResultList',
  );
  static const lettersButton = ValueKey<String>('synastry.lettersButton');
  static const letters = ValueKey<String>('synastry.letters');
  static const lettersList = ValueKey<String>('synastry.lettersList');
  static const lettersEmpty = ValueKey<String>('synastry.lettersEmpty');
  static const lettersLoading = ValueKey<String>('synastry.lettersLoading');
  static const lettersError = ValueKey<String>('synastry.lettersError');
  static const lettersRetryButton = ValueKey<String>(
    'synastry.lettersRetryButton',
  );

  // F-01 tab shell and chart pair.
  static const title = ValueKey<String>('synastry.title');
  static const subtitle = ValueKey<String>('synastry.subtitle');
  static const ownChart = ValueKey<String>('synastry.ownChart');
  static const partnerChart = ValueKey<String>('synastry.partnerChart');
  static const featurePanel = ValueKey<String>('synastry.featurePanel');

  // F-03 saved partner list.
  static const profileList = ValueKey<String>('synastry.profileList');
  static const profileListHeading = ValueKey<String>(
    'synastry.profileListHeading',
  );
  static const profileCapBanner = ValueKey<String>('synastry.profileCapBanner');

  /// Free-tier profile cap banner's upgrade action. The Pro-tier cap banner
  /// has nothing to buy, so it never renders this.
  static const profileCapUpgrade = ValueKey<String>(
    'synastry.profileCapUpgrade',
  );

  // Paywall affordances for an exhausted turn pool and a differentiated
  // workflow error (F-10 wiring — see synastry_screen.dart).
  /// Upgrade action offered next to the remaining-readings line once
  /// [SynastryWallet.turnsRemaining] hits zero, reachable even while the
  /// submit CTA itself stays disabled.
  static const walletPaywallCta = ValueKey<String>('synastry.walletPaywallCta');

  /// Retry action offered beside a network/timeout workflow error.
  static const errorRetry = ValueKey<String>('synastry.errorRetry');

  /// Upgrade action offered beside a quota (rate-limited) workflow error.
  static const errorPaywallCta = ValueKey<String>('synastry.errorPaywallCta');

  // F-05 pending.
  static const pendingScreen = ValueKey<String>('synastry.pendingScreen');
  static const pendingTitle = ValueKey<String>('synastry.pendingTitle');
  static const pendingScroll = ValueKey<String>('synastry.pendingScroll');
  static const pendingProgress = ValueKey<String>('synastry.pendingProgress');
  static ValueKey<String> pendingPhase(int phase) =>
      ValueKey<String>('synastry.pendingPhase.$phase');
  static ValueKey<String> pendingPhaseDescription(int phase) =>
      ValueKey<String>('synastry.pendingPhaseDescription.$phase');
  static ValueKey<String> pendingIndicator(int phase) =>
      ValueKey<String>('synastry.pendingIndicator.$phase');

  // F-06 sealed envelope.
  static const sealedScreen = ValueKey<String>('synastry.sealedScreen');
  static const sealedEnvelope = ValueKey<String>('synastry.sealedEnvelope');
  static const sealedLoading = ValueKey<String>('synastry.sealedLoading');
  static const sealedError = ValueKey<String>('synastry.sealedError');
  static const sealedRetryButton = ValueKey<String>(
    'synastry.sealedRetryButton',
  );

  // F-07 opened reading.
  static const readingScroll = ValueKey<String>('synastry.readingScroll');
  static const readingShimmer = ValueKey<String>('synastry.readingShimmer');
  static const readingSkeleton = ValueKey<String>('synastry.readingSkeleton');
  static const readingNarrative = ValueKey<String>('synastry.readingNarrative');
  static const readingBlurredContent = ValueKey<String>(
    'synastry.readingBlurredContent',
  );
  static const readingBlurredNarrative = ValueKey<String>(
    'synastry.readingBlurredNarrative',
  );
  static const readingUnlockButton = ValueKey<String>(
    'synastry.readingUnlockButton',
  );
  static const readingViewport = ValueKey<String>('synastry.readingViewport');
  static const readingScreen = ValueKey<String>('synastry.readingScreen');
  static const readingScore = ValueKey<String>('synastry.readingScore');
  static const readingOwnName = ValueKey<String>('synastry.readingOwnName');
  static const readingPartnerName = ValueKey<String>(
    'synastry.readingPartnerName',
  );
  static const readingOwnBirthDate = ValueKey<String>(
    'synastry.readingOwnBirthDate',
  );
  static const readingPartnerBirthDate = ValueKey<String>(
    'synastry.readingPartnerBirthDate',
  );
  static const readingOverviewTab = ValueKey<String>(
    'synastry.readingOverviewTab',
  );
  static const readingKootaTab = ValueKey<String>('synastry.readingKootaTab');
  static const readingHighlightsHeading = ValueKey<String>(
    'synastry.readingHighlightsHeading',
  );
  static const readingKootaHeading = ValueKey<String>(
    'synastry.readingKootaHeading',
  );
  static const readingLockedState = ValueKey<String>(
    'synastry.readingLockedState',
  );
  static const readingLockedTitle = ValueKey<String>(
    'synastry.readingLockedTitle',
  );
  static const readingLockedDescription = ValueKey<String>(
    'synastry.readingLockedDescription',
  );
  static const readingLockedUnlockButton = ValueKey<String>(
    'synastry.readingLockedUnlockButton',
  );

  // F-07a tight conjunctions section.
  static const readingTightConjunctionsCard = ValueKey<String>(
    'synastry.readingTightConjunctionsCard',
  );
  static const readingTightConjunctionsHeading = ValueKey<String>(
    'synastry.readingTightConjunctionsHeading',
  );

  // F-07a synastry overview section.
  static const readingOverviewCard = ValueKey<String>(
    'synastry.readingOverviewCard',
  );
  static const readingOverviewLabel = ValueKey<String>(
    'synastry.readingOverviewLabel',
  );
  static const readingOverviewHeadline = ValueKey<String>(
    'synastry.readingOverviewHeadline',
  );
  static const readingOverviewSupportingLine = ValueKey<String>(
    'synastry.readingOverviewSupportingLine',
  );

  /// The overview card's decorative corner sparkle (Figma `431:8210`).
  static const readingOverviewSparkle = ValueKey<String>(
    'synastry.readingOverviewSparkle',
  );

  /// The ornament rule between the highlights and the analysis cards
  /// (Figma `493:12322`).
  static const readingDividerOrnament = ValueKey<String>(
    'synastry.readingDividerOrnament',
  );

  // F-07b Ashta Koota panel: one parchment card holding every factor as a
  // compact row (Figma `461:9640`), distinct from F-07a's per-factor cards.
  static const readingKootaPanel = ValueKey<String>(
    'synastry.readingKootaPanel',
  );

  // F-07b dasha timeline card (Figma `461:9505`).
  static const readingDashaTimelineCard = ValueKey<String>(
    'synastry.readingDashaTimelineCard',
  );
  static const readingDashaTimelineHeading = ValueKey<String>(
    'synastry.readingDashaTimelineHeading',
  );
  static const readingDashaTimelineCanvas = ValueKey<String>(
    'synastry.readingDashaTimelineCanvas',
  );
  static const readingDashaTimelineLegend = ValueKey<String>(
    'synastry.readingDashaTimelineLegend',
  );
  static const readingDashaDetailSheet = ValueKey<String>(
    'synastry.readingDashaDetailSheet',
  );
  static const readingDashaSheetTitle = ValueKey<String>(
    'synastry.readingDashaSheetTitle',
  );
  static const readingDashaSheetYearRibbon = ValueKey<String>(
    'synastry.readingDashaSheetYearRibbon',
  );

  static ValueKey<String> readingDashaSheetPoint(String representativeDate) =>
      ValueKey<String>('synastry.readingDashaSheetPoint.$representativeDate');

  static ValueKey<String> readingDashaSheetLords(String representativeDate) =>
      ValueKey<String>('synastry.readingDashaSheetLords.$representativeDate');

  static ValueKey<String> readingDashaSheetMeaning(String representativeDate) =>
      ValueKey<String>('synastry.readingDashaSheetMeaning.$representativeDate');

  static ValueKey<String> readingDashaSheetMeaningMarkdown(
    String representativeDate,
  ) => ValueKey<String>(
    'synastry.readingDashaSheetMeaningMarkdown.$representativeDate',
  );

  static ValueKey<String> readingDashaSheetEvent(
    String representativeDate,
    String occursAtUtc, {
    required String kind,
    required String planet,
  }) => ValueKey<String>(
    'synastry.readingDashaSheetEvent.$representativeDate.$occursAtUtc.$kind.$planet',
  );

  static const readingDashaSheetEvidence = ValueKey<String>(
    'synastry.readingDashaSheetEvidence',
  );

  static ValueKey<String> readingDashaSheetCategory(String tag) =>
      ValueKey<String>('synastry.readingDashaSheetCategory.$tag');

  static ValueKey<String> readingDashaSheetConnector(String tag) =>
      ValueKey<String>('synastry.readingDashaSheetConnector.$tag');

  /// One Ashta Koota score card, keyed by the backend-provided factor name
  /// (stable, never localized — see [SynastryKootaScore.factor]).
  /// The factor/score line inside one Ashta Koota card.
  static ValueKey<String> readingKootaLabel(String factor) =>
      ValueKey<String>('synastry.readingKootaLabel.$factor');

  /// The same card's detail line ([SynastryKootaScore.detail]).
  static ValueKey<String> readingKootaDetail(String factor) =>
      ValueKey<String>('synastry.readingKootaDetail.$factor');

  static ValueKey<String> readingKootaCard(String factor) =>
      ValueKey<String>('synastry.readingKootaCard.$factor');

  /// One compact Ashta Koota row inside [readingKootaPanel], keyed by the same
  /// backend factor name the F-07a cards use.
  static ValueKey<String> readingKootaRow(String factor) =>
      ValueKey<String>('synastry.readingKootaRow.$factor');

  /// That row's factor name, score (`score/maxScore`) and progress bar.
  static ValueKey<String> readingKootaRowName(String factor) =>
      ValueKey<String>('synastry.readingKootaRowName.$factor');

  static ValueKey<String> readingKootaRowScore(String factor) =>
      ValueKey<String>('synastry.readingKootaRowScore.$factor');

  static ValueKey<String> readingKootaRowBar(String factor) =>
      ValueKey<String>('synastry.readingKootaRowBar.$factor');

  /// One tight-conjunction row's strength phrase, derived from the real orb.
  static ValueKey<String> readingTightConjunctionStrength(String pairId) =>
      ValueKey<String>('synastry.readingTightConjunctionStrength.$pairId');

  /// One plotted dasha year/tag marker, keyed by its first representative date.
  static ValueKey<String> readingDashaMarker(String representativeDate) =>
      ValueKey<String>('synastry.readingDashaMarker.$representativeDate');

  /// One year tick on the dasha timeline's x-axis.
  static ValueKey<String> readingDashaAxisTick(int year) =>
      ValueKey<String>('synastry.readingDashaAxisTick.$year');

  /// One tight-conjunction row's pair line, keyed by the planet pair (stable
  /// per [SynastryTightConjunction.planetA]/`planetB`, never localized).
  static ValueKey<String> readingTightConjunctionPair(String pairId) =>
      ValueKey<String>('synastry.readingTightConjunctionPair.$pairId');

  /// The same row's sign/orb line.
  static ValueKey<String> readingTightConjunctionDetail(String pairId) =>
      ValueKey<String>('synastry.readingTightConjunctionDetail.$pairId');

  static ValueKey<String> profile(String id) =>
      ValueKey<String>('synastry.profile.$id');

  /// Status line of one saved partner row in the F-03 list.
  static ValueKey<String> profileStatus(String id) =>
      ValueKey<String>('synastry.profileStatus.$id');
  static ValueKey<String> intent(String id) =>
      ValueKey<String>('synastry.intent.$id');
  static ValueKey<String> addressResult(int id) =>
      ValueKey<String>('synastry.addressResult.$id');
  static ValueKey<String> addressResultLabel(int id) =>
      ValueKey<String>('synastry.addressResultLabel.$id');
  static ValueKey<String> addressResultSelect(int id) =>
      ValueKey<String>('synastry.addressResultSelect.$id');
  static ValueKey<String> letter(String id) =>
      ValueKey<String>('synastry.letter.$id');

  /// The letters row's main line: the sealed preview sentence, or the
  /// partner name for an opened/locked row.
  static ValueKey<String> letterHeadline(String id) =>
      ValueKey<String>('synastry.letterHeadline.$id');

  /// The letters row's state label (sealed/opened/locked).
  static ValueKey<String> letterState(String id) =>
      ValueKey<String>('synastry.letterState.$id');
  static ValueKey<String> openLetter(String id) =>
      ValueKey<String>('synastry.openLetter.$id');
  static ValueKey<String> result(String id) =>
      ValueKey<String>('synastry.result.$id');
}
