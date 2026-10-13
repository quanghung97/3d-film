import 'package:flutter/foundation.dart';

/// Test keys for the Chart tab.
abstract final class ChartKey {
  /// The Chart tab's scrolling body.
  static const screen = ValueKey<String>('chart.screen');

  /// The top bar carrying the tab's title and subtitle.
  static const header = ValueKey<String>('chart.header');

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
  static const lifeMapScreen = ValueKey<String>('chart.lifeMap.screen');
  static const lifeMapTitle = ValueKey<String>('chart.lifeMap.title');
  static const lifeMapBack = ValueKey<String>('chart.lifeMap.back');
  static const lifeMapHousesTab = ValueKey<String>('chart.lifeMap.housesTab');
  static const lifeMapPlanetsTab = ValueKey<String>('chart.lifeMap.planetsTab');
  static const lifeMapScroll = ValueKey<String>('chart.lifeMap.scroll');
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
  static ValueKey<String> lifeMapHouseZodiac(int number) =>
      ValueKey<String>('chart.lifeMap.houseZodiac.$number');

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
  static ValueKey<String> lifeMapHouse(int number) =>
      ValueKey<String>('chart.lifeMap.house.$number');
  static ValueKey<String> lifeMapHouseName(int number) =>
      ValueKey<String>('chart.lifeMap.houseName.$number');
  static ValueKey<String> lifeMapHouseThemes(int number) =>
      ValueKey<String>('chart.lifeMap.houseThemes.$number');

  //* Life Aspects section keys.
  static const lifeAspectsTitle = ValueKey<String>('chart.lifeAspects.title');

  /// One reading tab, addressed by its `InterpretationDomain.name`.
  static ValueKey<String> lifeAspectTab(String name) =>
      ValueKey<String>('chart.lifeAspects.${name}Tab');

  /// The selected tab's streamed reading.
  static const lifeAspectContent = ValueKey<String>(
    'chart.lifeAspects.content',
  );
}
