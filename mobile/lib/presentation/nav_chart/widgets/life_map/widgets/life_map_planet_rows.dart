import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/extensions/partner_chart_result_life_map.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/models/life_map_planet_row_data.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/chart_life_map_table.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

/// The nine-planet list of the Life Map screen, or its loading, failure and
/// empty states.
///
/// Loading, failure and no-chart states reuse [ChartLifeMapTable] so both
/// tabs behave identically while the chart is not ready.
class LifeMapPlanetRows extends StatelessWidget {
  const LifeMapPlanetRows({
    required this.chartState,
    required this.onRetry,
    this.onPlanetSelected,
    super.key,
  });

  final LifeMapChartState chartState;

  /// Reloads the chart after a failed request.
  final VoidCallback onRetry;

  /// Opens the selected body's detail; rows are inert when null.
  final ValueChanged<LifeMapPlanetDetail>? onPlanetSelected;

  @override
  Widget build(BuildContext context) {
    final chart = chartState.chart;
    if (chartState.isBusy ||
        chartState.status == AppBlocStatus.failure ||
        chart == null) {
      return ChartLifeMapTable(chartState: chartState, onRetry: onRetry);
    }

    final l10n = AppLocalizations.of(context)!;
    final rows = chart.lifeMapPlanetRows(l10n);
    if (rows.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Text(
          l10n.chartLifeMapPlanetsEmpty,
          key: ChartKey.lifeMapPlanetEmpty,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text5Intrinsic128.copyWith(
            color: context.appColors.text.base.whiteSecondary,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          if (index > 0) SizedBox(height: 2.h),
          LifeMapPlanetRow(
            data: rows[index],
            isFirst: index == 0,
            onTap: onPlanetSelected == null
                ? null
                : () => onPlanetSelected!(rows[index].detail),
          ),
        ],
      ],
    );
  }
}

/// One planet: its artwork, name, position and lunar-mansion metadata.
class LifeMapPlanetRow extends StatelessWidget {
  const LifeMapPlanetRow({
    required this.data,
    required this.isFirst,
    this.onTap,
    super.key,
  });

  final LifeMapPlanetRowData data;
  final bool isFirst;

  /// Selects this body when its owner supplies an action.
  final VoidCallback? onTap;

  /// Every planet is drawn in the same square slot so differing transparent
  /// margins in the artwork do not make some bodies look larger.
  static const _artSlot = 40.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final id = data.planet.name;
    final art = data.planet.orbitArt;

    final rowKey = ChartKey.lifeMapPlanet(id);
    final row = ExcludeSemantics(
      child: Container(
        key: onTap == null ? rowKey : null,
        constraints: BoxConstraints(minHeight: 56.h),
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: isFirst
            ? null
            : BoxDecoration(
                border: Border(top: BorderSide(color: colors.border.faint)),
              ),
        child: Row(
          children: [
            SizedBox(
              width: _artSlot.r,
              height: _artSlot.r,
              child: art?.image.image(fit: BoxFit.contain),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.name,
                    key: ChartKey.lifeMapPlanetName(id),
                    style: body.text5Intrinsic128.medium.copyWith(
                      color: colors.text.base.white,
                    ),
                  ),
                  Text(
                    data.position,
                    key: ChartKey.lifeMapPlanetPosition(id),
                    style: body.text5Intrinsic128.copyWith(
                      color: colors.text.base.white,
                    ),
                  ),
                  Text(
                    data.mansion,
                    key: ChartKey.lifeMapPlanetMansion(id),
                    style: body.text5Intrinsic128.copyWith(
                      color: colors.text.base.whiteSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final label = '${data.name}, ${data.position}, ${data.mansion}';
    if (onTap == null) {
      return Semantics(container: true, label: label, child: row);
    }

    return Semantics(
      container: true,
      button: true,
      label: label,
      child: GestureDetector(
        key: rowKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}
