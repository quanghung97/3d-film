import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/extensions/partner_chart_result_life_map.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/models/life_map_house_row_data.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_house_row.dart';

/// The chart-house table (Figma `Table` `2174:27252`), or its loading,
/// failure and empty states.
///
/// Laid out inline: the Chart tab's own scroll view scrolls it.
class ChartLifeMapTable extends StatelessWidget {
  const ChartLifeMapTable({
    required this.chartState,
    required this.onRetry,
    this.onHouseSelected,
    super.key,
  });

  /// Current async chart state supplied by the section's Bloc boundary.
  final LifeMapChartState chartState;

  /// Reloads the chart after a failed request.
  final VoidCallback onRetry;

  /// Opens a loaded house from the row's original source facts, when supplied.
  final ValueChanged<LifeMapHouseDetail>? onHouseSelected;

  /// A chart has twelve houses, so the loading table shows twelve rows.
  static const _houseCount = 12;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = chartState.chart?.lifeMapHouseRows(l10n) ?? const [];

    return Column(
      key: ChartKey.lifeMapTable,
      children: _content(l10n: l10n, rows: rows),
    );
  }

  List<Widget> _content({
    required AppLocalizations l10n,
    required List<LifeMapHouseRowData> rows,
  }) {
    if (chartState.isBusy) {
      // The rows' own frames, so the table keeps its height when they land.
      return [
        Column(
          key: ChartKey.lifeMapTableSkeleton,
          children: [
            for (var position = 1; position <= _houseCount; position++) ...[
              if (position > 1) SizedBox(height: 2.h),
              LifeMapHouseRowPlaceholder(
                key: ChartKey.lifeMapSkeletonRow(position),
                isFirst: position == 1,
              ),
            ],
          ],
        ),
      ];
    }

    if (chartState.status == AppBlocStatus.failure) {
      return [
        _StatusMessage(
          message: l10n.lifeMapChartFailure,
          onRetry: onRetry,
          retryLabel: l10n.tryAgain,
        ),
      ];
    }

    if (chartState.isEmpty || rows.isEmpty) {
      return [_StatusMessage(message: l10n.lifeMapChartEmpty)];
    }

    final placeholder = l10n.lifeMapChartValueUnavailable;
    final numberCounts = <int, int>{};
    for (final row in rows) {
      final number = row.number;
      if (number != null) {
        numberCounts.update(number, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    return [
      for (var index = 0; index < rows.length; index++) ...[
        // Figma's table body spaces its rows 2pt apart.
        if (index > 0) SizedBox(height: 2.h),
        LifeMapHouseRow(
          number: rows[index].number,
          sourceIndex: numberCounts[rows[index].number] == 1
              ? null
              : rows[index].sourceIndex,
          label: l10n.lifeMapHouseNumber(rows[index].number ?? index + 1),
          name: rows[index].title ?? placeholder,
          meaning: rows[index].meaning ?? placeholder,
          isFirst: index == 0,
          sign: rows[index].sign,
          signLabel: rows[index].signLabel,
          onTap: onHouseSelected == null
              ? null
              : () => onHouseSelected!(rows[index].detail),
        ),
      ],
    ];
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.message, this.onRetry, this.retryLabel});

  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final body = context.textTheme.body;
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Text(
            message,
            key: ChartKey.lifeMapChartStatusMessage,
            textAlign: TextAlign.center,
            style: body.text5Intrinsic128.copyWith(
              color: colors.text.base.whiteSecondary,
            ),
          ),
          if (onRetry != null && retryLabel != null) ...[
            SizedBox(height: AppSpacing.md),
            AppButton(
              buttonKey: ChartKey.lifeMapChartRetry,
              label: retryLabel,
              variant: AppButtonVariant.link,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
