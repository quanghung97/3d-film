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
