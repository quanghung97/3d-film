import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_ask_priest_button.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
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

/// Shared wide action and caption from Figma `2574:28560`.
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
    return AppAskPriestButton.guidance(
      label: l10n.chartCycleAskPriest,
      description: l10n.planetDetailAskPriestDescription(planet),
      actionKey: ChartKey.planetAskPriest,
      artKey: ChartKey.planetPriestArt,
      descriptionKey: ChartKey.planetPriestDescription,
      onPressed: onTap,
    );
  }
}
