import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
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
    final colors = context.appColors.text;
    final body = context.textTheme.body;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Stack(
        children: [
          const Positioned.fill(
            child: AppCardBg(isDark: true, frameKey: ChartKey.housePriestFrame),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: ChartKey.houseAskPriest,
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 87),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 17.5,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.chartCycleAskPriest,
                            style: body.text3Intrinsic.regular.copyWith(
                              color: colors.yellow.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Padding(
                            padding: const EdgeInsets.only(right: 96),
                            child: Text(
                              l10n.houseDetailAskPriestDescription(house),
                              key: ChartKey.housePriestDescription,
                              style: body.text5Intrinsic128.regular.copyWith(
                                color: colors.base.white,
                              ),
                            ),
                          ),
                        ],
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
