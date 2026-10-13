import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/chart_life_map_table.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_planet_rows.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

/// Full-screen Life Map: the twelve houses or the nine planets of the
/// reader's persisted chart.
///
/// Reads the [LifeMapChartBloc] provided by its route.
class LifeMapScreen extends StatefulWidget {
  const LifeMapScreen({super.key});

  @override
  State<LifeMapScreen> createState() => _LifeMapScreenState();
}

class _LifeMapScreenState extends State<LifeMapScreen> {
  static const _planetsTab = 1;

  int _selectedTab = 0;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return AppScaffold(
      key: ChartKey.lifeMapScreen,
      hasAppBar: false,
      title: l10n.lifeMap,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  excludeSemantics: true,
                  child: AppBackButton(
                    key: ChartKey.lifeMapBack,
                    onPressed: _back,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.lifeMap,
                      key: ChartKey.lifeMapTitle,
                      style: context.textTheme.body.text1.medium.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppSegmentedTabs(
            key: ChartKey.lifeMapTabs,
            isTransparent: true,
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
          SizedBox(height: AppSpacing.md),
          Expanded(
            child: KeyedSubtree(
              key: PageStorageKey('life-map-tab-$_selectedTab'),
              child: SingleChildScrollView(
                key: ChartKey.lifeMapScroll,
                padding: EdgeInsets.only(bottom: AppSpacing.xl),
                child: BlocBuilder<LifeMapChartBloc, LifeMapChartState>(
                  builder: (context, state) {
                    void retry() => context.read<LifeMapChartBloc>().add(
                      const LifeMapChartEvent.refreshed(),
                    );
                    return _selectedTab == _planetsTab
                        ? LifeMapPlanetRows(chartState: state, onRetry: retry)
                        : ChartLifeMapTable(chartState: state, onRetry: retry);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
