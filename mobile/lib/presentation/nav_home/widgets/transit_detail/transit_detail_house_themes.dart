import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/transit/entities/transit_why.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Separate house themes below the chart connections (`2289:18516`, `2289:18520`).
class TransitDetailHouseThemes extends StatelessWidget {
  const TransitDetailHouseThemes({required this.themes, super.key});

  final List<TransitHouseTheme> themes;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.text.base.white;
    final body = context.textTheme.body;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24.r,
      children: [
        for (final theme in themes)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.homeTransitHouseLabel(theme.house),
                textAlign: TextAlign.center,
                style: body.text5Intrinsic.copyWith(color: color),
              ),
              SizedBox(height: 6.r),
              Text(
                theme.theme,
                textAlign: TextAlign.center,
                style: body.text3Intrinsic.copyWith(color: color),
              ),
            ],
          ),
      ],
    );
  }
}
