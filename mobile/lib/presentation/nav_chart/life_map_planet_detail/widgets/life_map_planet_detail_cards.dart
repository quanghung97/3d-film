import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// Unframed reading section from Figma `2538:25710` / `2538:25711`.
class LifeMapPlanetDetailCard extends StatelessWidget {
  const LifeMapPlanetDetailCard({
    required this.title,
    required this.child,
    this.titleKey,
    this.spacing = 8,
    super.key,
  });

  final String title;
  final Widget child;
  final Key? titleKey;
  final double spacing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          key: titleKey,
          style: context.textTheme.body.text3Intrinsic.regular.copyWith(
            color: context.appColors.text.yellow.primary,
          ),
        ),
      ),
      SizedBox(height: spacing),
      child,
    ],
  );
}

/// One placement fact as it appears in the chart, keyed by its [role].
typedef LifeMapPlanetPlacement = ({String role, String label, String value});

/// Raw chart facts from Figma `2538:25711`, without interpretation.
class LifeMapPlanetPlacementsCard extends StatelessWidget {
  const LifeMapPlanetPlacementsCard({required this.placements, super.key});

  final List<LifeMapPlanetPlacement> placements;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.body.text4Intrinsic.regular.copyWith(
      color: context.appColors.text.base.white,
    );
    return LifeMapPlanetDetailCard(
      key: ChartKey.planetPlacements,
      title: AppLocalizations.of(context)!.planetDetailPlacements,
      titleKey: ChartKey.planetPlacementsTitle,
      spacing: 12,
      child: Column(
        children: [
          for (final (index, placement) in placements.indexed) ...[
            if (index > 0) const SizedBox(height: 12),
            MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      placement.label,
                      key: ChartKey.planetPlacementLabel(placement.role),
                      style: style,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      placement.value,
                      key: ChartKey.planetPlacement(placement.role),
                      textAlign: TextAlign.end,
                      style: style,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Fully tappable consultation frame from Figma `2504:20060`.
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

    return Stack(
      children: [
        Positioned.fill(
          child: AppCardBg(
            isDark: true,
            frameKey: ChartKey.planetPriestFrame,
            frameAsset: Assets.images.lifemap.planetDetailPriestFrame,
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: ChartKey.planetAskPriest,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 87),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 17.5,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.homeTransitOrbitDetailAskPriest,
                    style: body.text3Intrinsic.regular.copyWith(
                      color: colors.yellow.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.only(right: 96),
                    child: Text(
                      l10n.planetDetailAskPriestDescription(planet),
                      key: ChartKey.planetPriestDescription,
                      style: body.text5Intrinsic128.regular.copyWith(
                        color: colors.base.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
