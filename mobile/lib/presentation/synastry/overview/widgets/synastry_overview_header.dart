import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// Title and subtitle for the Synastry overview.
class SynastryOverviewHeader extends StatelessWidget {
  const SynastryOverviewHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.synastryScreenTitle,
          key: SynastryKey.title,
          textAlign: TextAlign.center,
          style: typography.body.text1Intrinsic.medium.copyWith(
            color: colors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          l10n.synastryScreenSubtitle,
          key: SynastryKey.subtitle,
          textAlign: TextAlign.center,
          style: typography.body.text5Intrinsic128.copyWith(
            color: colors.text.base.whiteSecondary,
          ),
        ),
      ],
    );
  }
}
