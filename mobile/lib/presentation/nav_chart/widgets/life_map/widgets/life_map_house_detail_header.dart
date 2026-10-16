import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/life_map_house_detail.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_house_detail_content.dart';

/// House introduction and sign pairing from Figma `2538:25793` / `2538:25631`.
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
    final colors = context.appColors;
    final sign = detail.sign;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                l10n.houseDetailEyebrow(detail.number?.toString() ?? ''),
                key: ChartKey.houseDetailNumber,
                style: body.text5Intrinsic128.regular.copyWith(
                  color: colors.stroke.strokeColor2,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Container(width: 30, height: 1, color: colors.stroke.strokeColor2),
          ],
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Text(
            subtitle,
            key: ChartKey.houseDetailSubtitle,
            style: body.text2Intrinsic.regular.copyWith(
              color: colors.text.base.white,
            ),
          ),
        ),
        if (sign != null) ...[
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (_, constraints) {
              final size = math.min(200.0, constraints.maxWidth * 200 / 342);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        sign.displayName(l10n, mode: detail.mode),
                        key: ChartKey.houseDetailSign,
                        style: body.text0Intrinsic.regular.copyWith(
                          color: colors.text.base.white,
                        ),
                      ),
                    ),
                  ),
                  if (sign.lifeMapIconAsset case final art?) ...[
                    const SizedBox(width: 6),
                    art.svg(
                      key: ChartKey.houseDetailZodiac,
                      width: size,
                      height: size,
                      excludeFromSemantics: true,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}
