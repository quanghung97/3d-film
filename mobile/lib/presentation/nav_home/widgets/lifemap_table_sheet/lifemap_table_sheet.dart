import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/curved_ribbon_caption.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/lifemap_table_sheet/widgets/lifemap_table_sheet_content.dart';

/// The chart-house detail sheet opened from the Home Life Map card.
///
/// This widget owns the sheet-scoped [LifeMapChartBloc]. The visual sections
/// live in the adjacent `widgets/` directory so this file remains the public
/// composition entry point for the sheet.
class LifemapTableSheet extends StatelessWidget {
  const LifemapTableSheet({
    required this.onClose,
    required this.createChartBloc,
    super.key,
  });

  /// Called when the user taps the sheet close control.
  final VoidCallback onClose;

  /// Creates the short-lived Bloc owned by this sheet instance.
  final LifeMapChartBloc Function() createChartBloc;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createChartBloc()..add(const LifeMapChartEvent.started()),
    child: _LifemapTableSheetView(onClose: onClose),
  );
}

class _LifemapTableSheetView extends StatelessWidget {
  const _LifemapTableSheetView({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return FractionallySizedBox(
      key: HomeKey.lifeMapTableSheet,
      heightFactor: 0.95,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Assets.images.notificationDetailParchmentBackground.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            top: 180.h,
            child: SafeArea(
              top: false,
              child: BlocBuilder<LifeMapChartBloc, LifeMapChartState>(
                builder: (context, state) => LifeMapTableSheetContent(
                  chartState: state,
                  onRetry: () => context.read<LifeMapChartBloc>().add(
                    const LifeMapChartEvent.refreshed(),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 65.h,
            left: 0,
            right: 0,
            child: Center(
              child: CurvedRibbonCaption(
                key: HomeKey.lifeMapTableBanner,
                caption: l10n.lifeMapTableTitle,
                ribbon: Assets.images.notificationDetailRibbonBanner,
                width: 233.w,
                height: 112.h,
                style: body.text2.medium.copyWith(
                  color: colors.text.darkBlue.primary,
                ),
              ),
            ),
          ),
          Positioned(
            top: 12.h,
            right: 22.h,
            child: Semantics(
              button: true,
              label: l10n.lifeMapTableClose,
              child: GestureDetector(
                key: HomeKey.lifeMapTableClose,
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: Padding(
                  padding: EdgeInsets.all(6.r),
                  child: Assets.icons.hexTechClose.svg(
                    width: 29.r,
                    height: 29.r,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
