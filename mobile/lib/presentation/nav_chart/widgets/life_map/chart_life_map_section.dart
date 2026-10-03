import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/curved_ribbon_caption.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/chart_life_map_table.dart';

/// The Life Map ribbon and chart-house table at the top of the Chart tab
/// (Figma `2174:27247` and `2174:27250`).
///
/// This widget owns the section-scoped [LifeMapChartBloc]. The table itself
/// lives in the adjacent `widgets/` directory so this file remains the public
/// composition entry point for the section.
class ChartLifeMapSection extends StatelessWidget {
  const ChartLifeMapSection({required this.createChartBloc, super.key});

  /// Creates the Bloc owned by this section for as long as it is mounted.
  final LifeMapChartBloc Function() createChartBloc;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createChartBloc()..add(const LifeMapChartEvent.started()),
    child: const _ChartLifeMapSectionView(),
  );
}

class _ChartLifeMapSectionView extends StatelessWidget {
  const _ChartLifeMapSectionView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Column(
      key: ChartKey.lifeMapSection,
      children: [
        CurvedRibbonCaption(
          key: ChartKey.lifeMapBanner,
          caption: l10n.lifeMap,
          ribbon: Assets.images.notificationDetailRibbonBanner,
          width: 233.w,
          height: 112.h,
          style: body.text2.medium.copyWith(
            color: colors.text.darkBlue.primary,
          ),
        ),
        // Figma insets the 336pt table 11pt inside the 358pt content column
        // and leaves 24pt beneath it.
        Padding(
          padding: EdgeInsets.fromLTRB(11.w, 0, 11.w, 24.h),
          child: BlocBuilder<LifeMapChartBloc, LifeMapChartState>(
            builder: (context, state) => ChartLifeMapTable(
              chartState: state,
              onRetry: () => context.read<LifeMapChartBloc>().add(
                const LifeMapChartEvent.refreshed(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
