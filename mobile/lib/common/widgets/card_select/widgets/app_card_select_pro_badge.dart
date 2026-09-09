import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_card_select_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// The gated-tier badge displayed by [AppCardSelect].
class AppCardSelectProBadge extends StatelessWidget {
  const AppCardSelectProBadge({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final style = AppTypography.of(context).label.small;
    final label = Text(
      AppLocalizations.of(context)!.cardSelectPro,
      key: AppCardSelectKey.proLabel,
      style: style.copyWith(color: colors.text.accent),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.chip.selectedBackground.withValues(alpha: 0.15),
        border: Border.all(color: colors.border.secondary, width: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.r, vertical: 2.r),
        child: KeyedSubtree(
          key: AppCardSelectKey.proBadge,
          child: selected
              ? ShaderMask(
                  shaderCallback: (bounds) =>
                      AppGradients.primaryBorder.createShader(bounds),
                  blendMode: BlendMode.srcIn,
                  child: label,
                )
              : label,
        ),
      ),
    );
  }
}
