import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/lifemap_table_sheet/extensions/partner_chart_result_lifemap.dart';
import 'package:lifelight/presentation/nav_home/widgets/lifemap_table_sheet/models/lifemap_house_row_data.dart';
import 'package:lifelight/presentation/nav_home/widgets/lifemap_table_sheet/widgets/lifemap_house_row.dart';

/// Scrollable chart content for the Life Map detail sheet.
class LifeMapTableSheetContent extends StatelessWidget {
  const LifeMapTableSheetContent({
    required this.chartState,
    required this.onRetry,
    super.key,
  });

  /// Current async chart state supplied by the sheet's Bloc boundary.
  final LifeMapChartState chartState;

  /// Reloads the chart after a failed request.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = chartState.chart?.lifeMapHouseRows(l10n) ?? const [];

    return SingleChildScrollView(
      key: HomeKey.lifeMapTableScrollable,
      padding: EdgeInsets.fromLTRB(27.w, 0, 27.w, 40.h),
      child: Column(
        key: HomeKey.lifeMapTable,
        children: _content(l10n: l10n, rows: rows),
      ),
    );
  }

  List<Widget> _content({
    required AppLocalizations l10n,
    required List<LifeMapHouseRowData> rows,
  }) {
    if (chartState.isBusy) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: const AppCircularProgress(size: 28),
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
    return [
      for (var index = 0; index < rows.length; index++)
        LifeMapHouseRow(
          number: rows[index].number ?? index + 1,
          label: l10n.lifeMapHouseNumber(rows[index].number ?? index + 1),
          name: rows[index].title ?? placeholder,
          meaning: rows[index].meaning ?? placeholder,
          isLast: index == rows.length - 1,
        ),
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
            key: HomeKey.lifeMapChartStatusMessage,
            textAlign: TextAlign.center,
            style: body.text5Intrinsic128.copyWith(color: colors.text.muted),
          ),
          if (onRetry != null && retryLabel != null) ...[
            SizedBox(height: AppSpacing.md),
            AppButton(
              buttonKey: HomeKey.lifeMapChartRetry,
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
