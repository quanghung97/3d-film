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

/// The house-detail card frame: a faint gold hairline around the dark
/// life-cycle surface, opened by a yellow heading.
class LifeMapPlanetDetailCard extends StatelessWidget {
  const LifeMapPlanetDetailCard({
    required this.title,
    required this.child,
    this.titleKey,
    this.surfaceKey,
    super.key,
  });

  final String title;
  final Widget child;
  final Key? titleKey;
  final Key? surfaceKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        gradient: AppGradients.lifeCycleGoldWhite.scale(0.45),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Container(
        key: surfaceKey,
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
                title,
                key: titleKey,
                style: context.textTheme.body.text1Intrinsic.copyWith(
                  color: context.appColors.text.yellow.primary,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            child,
          ],
        ),
      ),
    );
  }
}

/// One placement fact as it appears in the chart, keyed by its [role].
typedef LifeMapPlanetPlacement = ({String role, String label, String value});

/// The planet's raw chart facts, one label/value row each.
class LifeMapPlanetPlacementsCard extends StatelessWidget {
  const LifeMapPlanetPlacementsCard({required this.placements, super.key});

  final List<LifeMapPlanetPlacement> placements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return KeyedSubtree(
      key: ChartKey.planetPlacements,
      child: LifeMapPlanetDetailCard(
        title: l10n.planetDetailPlacements,
        titleKey: ChartKey.planetPlacementsTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < placements.length; index++)
              Container(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                decoration: index == 0
                    ? null
                    : BoxDecoration(
                        border: Border(
                          top: BorderSide(color: colors.border.faint),
                        ),
                      ),
                child: MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          placements[index].label,
                          key: ChartKey.planetPlacementLabel(
                            placements[index].role,
                          ),
                          style: body.text4Normal140.copyWith(
                            color: colors.text.base.whiteSecondary,
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Text(
                          placements[index].value,
                          key: ChartKey.planetPlacement(placements[index].role),
                          textAlign: TextAlign.end,
                          style: body.text4Normal140.copyWith(
                            color: colors.text.base.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The closing Ask The Priest card, styled like the house detail's.
class LifeMapPlanetPriestCard extends StatelessWidget {
  const LifeMapPlanetPriestCard({
    required this.planet,
    required this.onTap,
    super.key,
  });

  final String planet;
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
          const Positioned.fill(child: AppCardBg(isDark: true)),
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
                  key: ChartKey.planetPriestArt,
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
              key: ChartKey.planetAskPriest,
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
                              l10n.planetDetailAskPriestDescription(planet),
                              key: ChartKey.planetPriestDescription,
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
