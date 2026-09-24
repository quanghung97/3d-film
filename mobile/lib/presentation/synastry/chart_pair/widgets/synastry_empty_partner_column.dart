import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_avatar.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_gradients.dart';

/// Empty partner column with the add-profile action.
class SynastryEmptyPartnerColumn extends StatelessWidget {
  const SynastryEmptyPartnerColumn({
    required this.label,
    required this.canAdd,
    required this.onAdd,
    super.key,
  });

  final String label;
  final bool canAdd;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: 140.r,
      child: Column(
        children: [
          TextGradient(
            gradient: AppGradients.primaryBorder,
            child: Text(label, style: typography.body.text5Intrinsic128.medium),
          ),
          SizedBox(height: 10.r),
          const SynastryAvatar(width: 140, height: 136),
          SizedBox(height: 16.r),
          if (canAdd)
            InkWell(
              key: SynastryKey.addProfile,
              onTap: onAdd,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: .end,
                  children: [
                    Assets.images.synastry.iconSynastryQuill.image(
                      width: 16.r,
                      height: 20.r,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.synastryAddChartAction,
                      style: typography.body.text5Intrinsic128.copyWith(
                        color: colors.text.base.white,
                        decoration: TextDecoration.underline,
                        decorationColor: colors.text.base.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
