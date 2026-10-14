import 'package:flutter/material.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_house_detail_content.dart';

class LifeMapHouseDetailHeader extends StatelessWidget {
  const LifeMapHouseDetailHeader({
    required this.detail,
    required this.subtitle,
    super.key,
  });

  final LifeMapHouseDetail detail;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final colors = context.appColors.text;
    final title = detail.title(l10n);
    final sign = detail.sign;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          subtitle,
          key: ChartKey.houseDetailSubtitle,
          textAlign: TextAlign.center,
          style: body.text4Normal140.copyWith(
            color: colors.base.whiteSecondary,
          ),
        ),
        if (sign?.iconAsset case final art?) ...[
          SizedBox(height: AppSpacing.xl),
          LayoutBuilder(
            builder: (_, constraints) {
              final size = constraints.maxWidth.clamp(0.0, 260.0);
              return Center(
                child: art.svg(
                  key: ChartKey.houseDetailZodiac,
                  width: size,
                  height: size,
                  excludeFromSemantics: true,
                ),
              );
            },
          ),
        ],
        SizedBox(height: AppSpacing.lg),
        if (sign != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.houseDetailZodiacLabel,
                      style: body.text4Normal140.copyWith(
                        color: colors.yellow.primary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      sign.displayName(l10n, mode: detail.mode),
                      key: ChartKey.houseDetailSign,
                      style: body.text2Intrinsic.copyWith(
                        color: colors.base.white,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  title,
                  key: ChartKey.houseDetailNumber,
                  textAlign: TextAlign.end,
                  style: body.text2Intrinsic.copyWith(
                    color: colors.yellow.primary,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
