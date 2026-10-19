import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_ask_priest_button.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/widgets/life_map_theme_decoration.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// Theme pills and ornamental divider from Figma `2538:25823` / `2538:25828`.
class LifeMapHouseThemes extends StatelessWidget {
  const LifeMapHouseThemes({required this.keywords, super.key});

  final String keywords;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const LifeMapThemeDivider(key: ChartKey.houseOverviewDivider),
        const SizedBox(height: 24),
        Wrap(
          key: ChartKey.houseOverviewKeywords,
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final keyword in keywords.split(' · '))
              LifeMapThemePill(label: keyword),
          ],
        ),
      ],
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
    return AppAskPriestButton.guidance(
      label: l10n.chartCycleAskPriest,
      description: l10n.houseDetailAskPriestDescription(house),
      actionKey: ChartKey.houseAskPriest,
      artKey: ChartKey.housePriestArt,
      descriptionKey: ChartKey.housePriestDescription,
      onPressed: onTap,
    );
  }
}
