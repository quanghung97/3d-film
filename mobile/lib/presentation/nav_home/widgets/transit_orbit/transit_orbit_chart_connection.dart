import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/common/display/transit_why_display.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// Chart connections from the detail's Figma frames `2262:17914`–`2262:17940`.
class TransitOrbitChartConnection extends StatelessWidget {
  const TransitOrbitChartConnection({required this.why, super.key});

  final TransitWhy why;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final factStyle = body.text4Normal140.copyWith(
      color: colors.text.base.white,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1.r, thickness: 1.r, color: colors.stroke.strokeColor3),
        SizedBox(height: 12.r),
        //* Chart Header Section: vocabulary follows the card's calculation mode.
        Text(
          l10n.homeTransitChartHeader(why.mode.wireValue),
          key: HomeKey.transitOrbitDetailChartTitle,
          textAlign: TextAlign.center,
          style: body.text4Intrinsic.semibold.copyWith(
            color: colors.text.base.white,
          ),
        ),
        if (why.transit.isNotEmpty) ...[
          SizedBox(height: 12.r),
          //* Transit Facts Section: every transiting planet and linked house.
          Column(
            key: HomeKey.transitOrbitDetailChartFacts,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4.r,
            children: [
              for (final fact in why.transit)
                LifelightMarkdown(
                  l10n.homeTransitChartFact(
                    '**${fact.planet.displayName(l10n, mode: why.mode)}**',
                    fact.sign.displayName(l10n, mode: why.mode),
                    fact.house,
                    fact.source,
                  ),
                  style: factStyle,
                  styleSheet: LifelightMarkdownStyleSheet(
                    strongStyle: factStyle.semibold,
                  ),
                ),
            ],
          ),
        ],
        if (why.dashaPeriods.isNotEmpty) ...[
          SizedBox(height: 12.r),
          //* Periods Section: period lords, governed houses and natal placements.
          Column(
            key: HomeKey.transitOrbitDetailChartPeriods,
            spacing: 12.r,
            children: [
              for (final period in why.dashaPeriods)
                _ConnectionRow(text: period.description(l10n, why.mode)),
            ],
          ),
        ],
        if (why.matches.isNotEmpty) ...[
          SizedBox(height: 12.r),
          //* Matches Section: direct and indirect links from the card's matches.
          Column(
            key: HomeKey.transitOrbitDetailChartMatches,
            spacing: 12.r,
            children: [
              for (final match in why.matches)
                _ConnectionRow(text: match.description(l10n, why.mode)),
            ],
          ),
        ],
        if (why.houseThemes.isNotEmpty) ...[
          SizedBox(height: 12.r),
          //* House Themes Section: partner-authored meanings for affected houses.
          Column(
            key: HomeKey.transitOrbitDetailChartHouseThemes,
            spacing: 12.r,
            children: [
              for (final theme in why.houseThemes)
                _ConnectionRow(
                  text: l10n.homeTransitChartHouseTheme(
                    theme.house,
                    theme.theme,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ConnectionRow extends StatelessWidget {
  const _ConnectionRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ExcludeSemantics(
        child: Assets.images.synastry.imageSynastryOverviewSparkle.image(
          width: 24.r,
          height: 23.304.r,
          fit: BoxFit.contain,
        ),
      ),
      SizedBox(width: 6.r),
      Expanded(
        child: Text(
          text,
          style: context.textTheme.body.text4Normal140.copyWith(
            color: context.appColors.text.base.whiteSecondary,
          ),
        ),
      ),
    ],
  );
}
