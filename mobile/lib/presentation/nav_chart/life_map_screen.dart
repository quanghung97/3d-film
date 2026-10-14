import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/chart_life_map_table.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_planet_rows.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

/// The reader's actual chart houses and planetary placements.
class LifeMapScreen extends StatefulWidget {
  const LifeMapScreen({super.key});

  @override
  State<LifeMapScreen> createState() => _LifeMapScreenState();
}

class _LifeMapScreenState extends State<LifeMapScreen> {
  static const _planetsTab = 1;
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      key: ChartKey.lifeMapScreen,
      title: l10n.lifeMap,
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.home),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSegmentedTabs(
            key: ChartKey.lifeMapTabs,
            items: [
              AppSegmentedTabItem(
                label: l10n.chartLifeMapHousesTab,
                itemKey: ChartKey.lifeMapHousesTab,
                isExpanded: true,
              ),
              AppSegmentedTabItem(
                label: l10n.chartLifeMapPlanetsTab,
                itemKey: ChartKey.lifeMapPlanetsTab,
                isExpanded: true,
              ),
            ],
            selectedIndex: _selectedTab,
            onChanged: (index) => setState(() => _selectedTab = index),
          ),
          SizedBox(height: AppSpacing.xl),
          Expanded(
            child: BlocBuilder<LifeMapChartBloc, LifeMapChartState>(
              builder: (context, state) {
                void retry() => context.read<LifeMapChartBloc>().add(
                  const LifeMapChartEvent.refreshed(),
                );
                return KeyedSubtree(
                  key: PageStorageKey('life-map-tab-$_selectedTab'),
                  child: SingleChildScrollView(
                    key: ChartKey.lifeMapScroll,
                    padding: EdgeInsets.only(bottom: AppSpacing.xl),
                    child: _selectedTab == _planetsTab
                        ? LifeMapPlanetRows(
                            chartState: state,
                            onRetry: retry,
                            onPlanetSelected: (detail) => context.push<void>(
                              Routes.lifeMapPlanetDetail,
                              extra: detail,
                            ),
                          )
                        : ChartLifeMapTable(
                            chartState: state,
                            onRetry: retry,
                            onHouseSelected: (detail) => context.push<void>(
                              Routes.lifeMapHouseDetail,
                              extra: detail,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
