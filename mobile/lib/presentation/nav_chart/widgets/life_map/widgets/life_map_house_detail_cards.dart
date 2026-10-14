import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

class LifeMapHouseOverviewCard extends StatelessWidget {
  const LifeMapHouseOverviewCard({
    required this.houseDescription,
    required this.keywords,
    this.signDescription,
    super.key,
  });

  final Widget houseDescription;
  final Widget? signDescription;
  final String keywords;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors.text;
    final body = context.textTheme.body;

    return Container(
      key: ChartKey.houseOverviewBorder,
      padding: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        gradient: AppGradients.lifeCycleGoldWhite.scale(0.45),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Container(
        key: ChartKey.houseOverviewSurface,
        padding: EdgeInsets.all(AppSpacing.lg + AppSpacing.xs),
        decoration: BoxDecoration(
          gradient: AppGradients.lifeCycleBackground,
          borderRadius: BorderRadius.circular(AppRadius.md - 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.overview,
                style: body.text1Intrinsic.copyWith(
                  color: colors.yellow.primary,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              keywords,
              key: ChartKey.houseOverviewKeywords,
              style: body.text4Normal140.copyWith(
                color: colors.base.whiteSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                key: ChartKey.houseOverviewDivider,
                width: 36,
                height: 1,
                decoration: BoxDecoration(
                  gradient: AppGradients.lifeCycleGoldWhite.scale(0.6),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            houseDescription,
            if (signDescription case final description?) ...[
              SizedBox(height: AppSpacing.lg),
              description,
            ],
          ],
        ),
      ),
    );
  }
}

class LifeMapHousePriestCard extends StatelessWidget {
  const LifeMapHousePriestCard({
    required this.house,
    required this.onTap,
    super.key,
  });

  final String house;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors.text;
    final body = context.textTheme.body;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Stack(
        children: [
          const Positioned.fill(
            child: AppCardBg(isDark: true, frameKey: ChartKey.housePriestFrame),
          ),
          Positioned(
            top: 0,
            bottom: 0,
            right: AppSpacing.xl,
            width: 112,
            child: IgnorePointer(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.transparent, Colors.white],
                ).createShader(bounds),
                child: Assets.images.conversationComposeEmpty.image(
                  key: ChartKey.housePriestArt,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: ChartKey.houseAskPriest,
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 120),
                padding: EdgeInsets.all(AppSpacing.lg + AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.chartCycleAskPriest,
                            style: body.text2Intrinsic.copyWith(
                              color: colors.yellow.primary,
                            ),
                          ),
                          SizedBox(height: AppSpacing.sm),
                          Padding(
                            padding: const EdgeInsets.only(right: 44),
                            child: Text(
                              l10n.houseDetailAskPriestDescription(house),
                              key: ChartKey.housePriestDescription,
                              style: body.text5Normal140.copyWith(
                                color: colors.base.whiteSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    RotatedBox(
                      quarterTurns: 2,
                      child: Assets.icons.chevronLeft.svg(
                        width: 14,
                        height: 14,
                        colorFilter: ColorFilter.mode(
                          colors.yellow.primary,
                          BlendMode.srcIn,
                        ),
                        excludeFromSemantics: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
