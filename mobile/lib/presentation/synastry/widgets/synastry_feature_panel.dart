import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// F-01 empty-state panel: the bird illustration above a card explaining
/// what a Synastry reading covers.
class SynastryFeaturePanel extends StatelessWidget {
  const SynastryFeaturePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final colors = context.appColors;

    final bullets = [
      l10n.synastryFeatureCompatibilityPoints,
      l10n.synastryFeaturePlanetaryConjunctions,
      l10n.synastryFeatureKarmicBonding,
      l10n.synastryFeatureSealedRemedies,
    ];

    return Column(
      key: SynastryKey.featurePanel,
      children: [
        Assets.images.synastry.imageSynastryBird.image(
          width: 94.r,
          height: 88.r,
        ),
        SizedBox(height: AppSpacing.lg),
        Stack(
          children: [
            const Positioned.fill(child: AppCardBg(isActive: true)),
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final bullet in bullets)
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: [
                          Assets.images.synastry.iconSynastryStar.svg(
                            width: 12.r,
                            height: 12.r,
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              bullet,
                              style: typography.body.text5Intrinsic128.copyWith(
                                color: colors.text.darkBlue.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
