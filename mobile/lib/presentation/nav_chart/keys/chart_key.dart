import 'package:flutter/widgets.dart';

/// Test keys for the Chart tab.
abstract final class ChartKey {
  /// The small action replacing a topic reading until birth time is verified.
  static const birthTimeRectificationAction = ValueKey<String>(
    'chart.birthTime.rectificationAction',
  );
  static const birthTimeRequired = ValueKey<String>('chart.birthTime.required');
  /// The Chart tab's scrolling body.
  static const screen = ValueKey<String>('chart.screen');

  /// The top bar carrying the tab's title and subtitle.
  static const header = ValueKey<String>('chart.header');
  static const headerEvidenceBoundary = ValueKey<String>(
    'chart.headerEvidenceBoundary',
  );

  /// The line above the Rectification card; its copy depends on whether the
  /// reader already has a Life Map.
  static const rectificationHint = ValueKey<String>('chart.rectificationHint');

  /// The card that opens the birth-time rectification flow.
  static const rectificationCard = ValueKey<String>('chart.rectificationCard');
  static const rectificationCardTitle = ValueKey<String>(
    'chart.rectificationCardTitle',
  );
  static const rectificationCardSubtitle = ValueKey<String>(
    'chart.rectificationCardSubtitle',
  );

  /// The toast shown when a subscriber taps the rectification card with
  /// their monthly allowance already spent.
  static const rectificationQuotaToastMessage = ValueKey<String>(
    'chart.rectificationQuotaToastMessage',
  );

  /// The card that opens Synastry.
  static const synastryCard = ValueKey<String>('chart.synastryCard');
  static const synastryCardTitle = ValueKey<String>('chart.synastryCardTitle');
  static const synastryCardSubtitle = ValueKey<String>(
    'chart.synastryCardSubtitle',
  );

  /// The gilded ornament under the cards.
  static const ornament = ValueKey<String>('chart.ornament');

  static const lifeMapAction = ValueKey<String>('chart.lifeMap.action');
  static const headerTitle = ValueKey<String>('chart.header.title');
  static const headerSubtitle = ValueKey<String>('chart.header.subtitle');
  static const houseOverviewBorder = ValueKey<String>(
    'chart.houseDetail.overviewBorder',
  );
  static const houseOverviewSurface = ValueKey<String>(
    'chart.houseDetail.overviewSurface',
  );
  static const housePlanetsBorder = ValueKey<String>(
    'chart.houseDetail.planetsBorder',
  );
  static const housePlanetsSurface = ValueKey<String>(
    'chart.houseDetail.planetsSurface',
  );
  static const houseDetail = ValueKey<String>('chart.houseDetail.screen');
  static const houseDetailScroll = ValueKey<String>('chart.houseDetail.scroll');
  static const houseDetailBack = ValueKey<String>('chart.houseDetail.back');
  static const houseDetailTitle = ValueKey<String>('chart.houseDetail.title');
  static const houseDetailZodiac = ValueKey<String>('chart.houseDetail.zodiac');
  static const houseDetailSign = ValueKey<String>('chart.houseDetail.sign');
  static const houseDetailSubtitle = ValueKey<String>(
    'chart.houseDetail.subtitle',
  );
  static const houseDetailNumber = ValueKey<String>('chart.houseDetail.number');
  static const houseDetailPlanets = ValueKey<String>(
    'chart.houseDetail.planets',
  );
  static const houseOverviewKeywords = ValueKey<String>(
    'chart.houseDetail.keywords',
  );
  static const houseOverviewDivider = ValueKey<String>(
    'chart.houseDetail.divider',
  );
  static const housePriestDescription = ValueKey<String>(
    'chart.houseDetail.priestDescription',
  );
  static const housePriestArt = ValueKey<String>('chart.houseDetail.priestArt');
  static const housePriestFrame = ValueKey<String>(
    'chart.houseDetail.priestFrame',
  );
  static const houseMeaningLabel = ValueKey<String>(
    'chart.houseDetail.houseMeaningLabel',
  );
  static const zodiacMeaningLabel = ValueKey<String>(
    'chart.houseDetail.zodiacMeaningLabel',
  );
  static const houseMeaning = ValueKey<String>(
    'chart.houseDetail.houseMeaning',
  );
  static const zodiacMeaning = ValueKey<String>(
    'chart.houseDetail.zodiacMeaning',
  );
  static const housePlanetStatus = ValueKey<String>(
    'chart.houseDetail.planetStatus',
  );
  static const planetDetail = ValueKey<String>('chart.planetDetail.screen');
  static const planetDetailScroll = ValueKey<String>(
    'chart.planetDetail.scroll',
  );
  static const planetDetailSubtitle = ValueKey<String>(
    'chart.planetDetail.subtitle',
  );
  static const planetDetailArt = ValueKey<String>('chart.planetDetail.art');
  static const planetBackground = ValueKey<String>(
    'chart.planetDetail.background',
  );
  static const planetBackgroundStar = ValueKey<String>(
    'chart.planetDetail.backgroundStar',
  );
  static const planetDivider = ValueKey<String>('chart.planetDetail.divider');
  static const planetDividerStar = ValueKey<String>(
    'chart.planetDetail.dividerStar',
  );
  static const planetPriestFrame = ValueKey<String>(
    'chart.planetDetail.priestFrame',
  );
  static ValueKey<String> planetKeyword(String role) =>
      ValueKey<String>('chart.planetDetail.keyword.$role');
  static const planetAbout = ValueKey<String>('chart.planetDetail.about');
  static const planetAboutSurface = ValueKey<String>(
    'chart.planetDetail.aboutSurface',
  );
  static const planetMeaning = ValueKey<String>('chart.planetDetail.meaning');
  static const planetPlacements = ValueKey<String>(
    'chart.planetDetail.placements',
  );
  static const planetPlacementsTitle = ValueKey<String>(
    'chart.planetDetail.placementsTitle',
  );
  static const planetAskPriest = ValueKey<String>(
    'chart.planetDetail.askPriest',
  );
  static const planetPriestArt = ValueKey<String>(
    'chart.planetDetail.priestArt',
  );
  static const planetPriestDescription = ValueKey<String>(
    'chart.planetDetail.priestDescription',
  );
  static ValueKey<String> planetPlacement(String role) =>
      ValueKey<String>('chart.planetDetail.placement.$role');
  static ValueKey<String> planetPlacementLabel(String role) =>
      ValueKey<String>('chart.planetDetail.placementLabel.$role');

  static const houseAskPriest = ValueKey<String>('chart.houseDetail.askPriest');
  static ValueKey<String> basicInfoStatus(String kind) =>
      ValueKey<String>('chart.basicInfo.status.$kind');
  static ValueKey<String> basicInfoRetry(String kind) =>
      ValueKey<String>('chart.basicInfo.retry.$kind');
  static ValueKey<String> basicInfoLoading(String kind) =>
      ValueKey<String>('chart.basicInfo.loading.$kind');
  static ValueKey<String> lifeMapPlanetMeaning(String planet) =>
      ValueKey<String>('chart.lifeMap.planetMeaning.$planet');
  static ValueKey<String> housePlanet(String id) =>
      ValueKey<String>('chart.houseDetail.planet.$id');
  static ValueKey<String> housePlanetArt(String id) =>
      ValueKey<String>('chart.houseDetail.planetArt.$id');
  static ValueKey<String> housePlanetName(String id) =>
      ValueKey<String>('chart.houseDetail.planetName.$id');
  static ValueKey<String> housePlanetDegree(String id) =>
      ValueKey<String>('chart.houseDetail.planetDegree.$id');
  static ValueKey<String> housePlanetSign(String id) =>
      ValueKey<String>('chart.houseDetail.planetSign.$id');
  static ValueKey<String> housePlanetMotion(String id) =>
      ValueKey<String>('chart.houseDetail.planetMotion.$id');
  static ValueKey<String> housePlanetDot(String id, String role) =>
      ValueKey<String>('chart.houseDetail.planetDot.$id.$role');

  static const lifeMapScreen = ValueKey<String>('chart.lifeMap.screen');
  static const lifeMapTitle = ValueKey<String>('chart.lifeMap.title');
  static const lifeMapBack = ValueKey<String>('chart.lifeMap.back');
  static const lifeMapHousesTab = ValueKey<String>('chart.lifeMap.housesTab');
  static const lifeMapPlanetsTab = ValueKey<String>('chart.lifeMap.planetsTab');
  static const lifeMapScroll = ValueKey<String>('chart.lifeMap.scroll');
  static const lifeMapHouseCatalogScroll = PageStorageKey<String>(
    'chart.lifeMap.housesScroll',
  );
  static const lifeMapPlanetCatalogScroll = PageStorageKey<String>(
    'chart.lifeMap.planetsScroll',
  );
  static const lifeMapPlanetEmpty = ValueKey<String>(
    'chart.lifeMap.planetEmpty',
  );
  static ValueKey<String> lifeMapPlanet(String planet) =>
      ValueKey<String>('chart.lifeMap.planet.$planet');
  static ValueKey<String> lifeMapPlanetName(String planet) =>
      ValueKey<String>('chart.lifeMap.planetName.$planet');
  static ValueKey<String> lifeMapPlanetPosition(String planet) =>
      ValueKey<String>('chart.lifeMap.planetPosition.$planet');
  static ValueKey<String> lifeMapPlanetMansion(String planet) =>
      ValueKey<String>('chart.lifeMap.planetMansion.$planet');
  static ValueKey<String> lifeMapHouseZodiac(int? number, {int? sourceIndex}) =>
      _lifeMapHouseKey('houseZodiac', number, sourceIndex);

  static const cyclesSection = ValueKey<String>('chart.cycles.section');
  static const cyclesTitle = ValueKey<String>('chart.cycles.title');
  static const cyclesTabs = ValueKey<String>('chart.cycles.tabs');
  static const lifeMapTabs = ValueKey<String>('chart.lifeMap.tabs');
  static const cyclesLoading = ValueKey<String>('chart.cycles.loading');
  static const cycleSkeletonTimeline = ValueKey<String>(
    'chart.cycles.skeletonTimeline',
  );
  static const cycleSkeletonSummary = ValueKey<String>(
    'chart.cycles.skeletonSummary',
  );
  static const cycleSkeletonArt = ValueKey<String>('chart.cycles.skeletonArt');
  static const cycleSummarySurface = ValueKey<String>(
    'chart.cycles.summarySurface',
  );
  static const cycleProgressFill = ValueKey<String>(
    'chart.cycles.progressFill',
  );
  static const cycleMeaning = ValueKey<String>('chart.cycles.meaning');
  static const cycleMeaningMarkdown = ValueKey<String>(
    'chart.cycles.meaningMarkdown',
  );
  static const cycleMeaningText = ValueKey<String>('chart.cycles.meaningText');
  static const cyclesEvidence = ValueKey<String>('chart.cycles.evidence');
  static const cycleAskPriest = ValueKey<String>('chart.cycles.askPriest');
  static const cyclePriestArt = ValueKey<String>('chart.cycles.priestArt');
  static const cyclePriestCrop = ValueKey<String>('chart.cycles.priestCrop');
  static const cyclePriestTitle = ValueKey<String>('chart.cycles.priestTitle');
  static const cyclePriestChevron = ValueKey<String>(
    'chart.cycles.priestChevron',
  );
  static const cyclesStatus = ValueKey<String>('chart.cycles.status');
  static const cyclesRetry = ValueKey<String>('chart.cycles.retry');
  static const cyclesTimeline = ValueKey<String>('chart.cycles.timeline');
  static const cyclePrevious = ValueKey<String>('chart.cycles.previous');
  static const cycleNext = ValueKey<String>('chart.cycles.next');
  static const cycleSummaryYears = ValueKey<String>(
    'chart.cycles.summaryYears',
  );
  static const cyclesConnector = ValueKey<String>('chart.cycles.connector');
  static ValueKey<String> cycleTab(String tier) =>
      ValueKey<String>('chart.cycles.tab.$tier');
  static ValueKey<String> cycleItem(String id) =>
      ValueKey<String>('chart.cycles.item.$id');
  static ValueKey<String> cycleName(String id) =>
      ValueKey<String>('chart.cycles.name.$id');
  static ValueKey<String> cycleYears(String id) =>
      ValueKey<String>('chart.cycles.years.$id');
  static ValueKey<String> cycleArt(String id) =>
      ValueKey<String>('chart.cycles.art.$id');
  static ValueKey<String> cycleHalo(String id) =>
      ValueKey<String>('chart.cycles.halo.$id');
  static ValueKey<String> cycleRing(String id) =>
      ValueKey<String>('chart.cycles.ring.$id');
  static ValueKey<String> cycleJoinLeft(String id) =>
      ValueKey<String>('chart.cycles.joinLeft.$id');
  static ValueKey<String> cycleJoinRight(String id) =>
      ValueKey<String>('chart.cycles.joinRight.$id');
  static const cycleSummary = ValueKey<String>('chart.cycles.summary');
  static const cycleSummaryHeader = ValueKey<String>(
    'chart.cycles.summaryHeader',
  );
  static const cycleSummaryTitle = ValueKey<String>(
    'chart.cycles.summaryTitle',
  );
  static const cycleSummaryDates = ValueKey<String>(
    'chart.cycles.summaryDates',
  );
  static const cycleCountdown = ValueKey<String>('chart.cycles.countdown');
  static const cycleProgress = ValueKey<String>('chart.cycles.progress');
  static const cycleElapsed = ValueKey<String>('chart.cycles.elapsed');
  static const cycleRemaining = ValueKey<String>('chart.cycles.remaining');

  //* Life Map section keys.
  static const lifeMapSection = ValueKey<String>('chart.lifeMap.section');
  static const lifeMapBanner = ValueKey<String>('chart.lifeMap.banner');
  static const lifeMapTable = ValueKey<String>('chart.lifeMap.table');

  /// The placeholder rows standing in for the table while the chart loads.
  static const lifeMapTableSkeleton = ValueKey<String>(
    'chart.lifeMap.tableSkeleton',
  );

  /// One placeholder row, by its position 1–12.
  static ValueKey<String> lifeMapSkeletonRow(int position) =>
      ValueKey<String>('chart.lifeMap.skeletonRow.$position');
  static const lifeMapChartStatusMessage = ValueKey<String>(
    'chart.lifeMap.chartStatusMessage',
  );
  static const lifeMapChartRetry = ValueKey<String>('chart.lifeMap.chartRetry');
  static ValueKey<String> lifeMapHouse(int? number, {int? sourceIndex}) =>
      _lifeMapHouseKey('house', number, sourceIndex);
  static ValueKey<String> lifeMapHouseName(int? number, {int? sourceIndex}) =>
      _lifeMapHouseKey('houseName', number, sourceIndex);
  static ValueKey<String> lifeMapHouseThemes(int? number, {int? sourceIndex}) =>
      _lifeMapHouseKey('houseThemes', number, sourceIndex);

  static ValueKey<String> _lifeMapHouseKey(
    String role,
    int? number,
    int? sourceIndex,
  ) => ValueKey<String>(
    sourceIndex == null
        ? 'chart.lifeMap.$role.$number'
        : 'chart.lifeMap.$role.source.$sourceIndex',
  );

  //* Life Aspects section keys.
  static const lifeAspectsTitle = ValueKey<String>('chart.lifeAspects.title');

  /// One reading tab, addressed by its `InterpretationDomain.name`.
  static ValueKey<String> lifeAspectTab(String name) =>
      ValueKey<String>('chart.lifeAspects.${name}Tab');

  /// Rendered reading capture boundary used by the feature test harness.
  static const lifeAspectWaitingEvidence = ValueKey<String>(
    'chart.lifeAspects.waitingEvidence',
  );

  /// The selected tab's streamed reading.
  static const lifeAspectContent = ValueKey<String>(
    'chart.lifeAspects.content',
  );
  static const lifeAspectPreview = ValueKey<String>(
    'chart.lifeAspects.preview',
  );
  static const lifeAspectBlurredContent = ValueKey<String>(
    'chart.lifeAspects.blurredContent',
  );
  static const lifeAspectUnlockButton = ValueKey<String>(
    'chart.lifeAspects.unlockButton',
  );
  static const lifeAspectBlurTint = ValueKey<String>(
    'chart.lifeAspects.blurTint',
  );
  static const lifeAspectUnlockIcon = ValueKey<String>(
    'chart.lifeAspects.unlockIcon',
  );
  static const lifeAspectPreviewSemantics = ValueKey<String>(
    'chart.lifeAspects.previewSemantics',
  );
  static const lifeAspectPaywallScreen = ValueKey<String>(
    'chart.lifeAspects.paywallScreen',
  );
  static const lifeAspectScroll = ValueKey<String>('chart.lifeAspects.scroll');
}
