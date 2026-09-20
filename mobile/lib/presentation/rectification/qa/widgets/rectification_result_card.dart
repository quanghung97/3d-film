import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E3/E6's terminal `bubble-ai-special` (Figma `319:1705`): the
/// preliminary result — [proposedTime] is the session's top (highest
/// confidence) candidate — with Apply/Skip actions.
class RectificationResultCard extends StatelessWidget {
  const RectificationResultCard({
    required this.proposedTime,
    required this.onApply,
    required this.onSkip,
    super.key,
  });

  final ProposedTime proposedTime;
  final VoidCallback onApply;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Container(
      key: RectificationKey.qaResultCard,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: colors.border.strong, width: 1.5.r),
        boxShadow: [
          BoxShadow(
            color: colors.border.strong.withValues(alpha: 0.2),
            blurRadius: 16.r,
            offset: Offset(0, 4.r),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          //* Label Section: `Kết quả sơ bộ` (Figma `319:1706`/`319:1707`).
          Text(
            l10n.rectificationQaResultLabel,
            style: body.text4.bold.copyWith(
              color: colors.text.darkBlue.primary,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          //* Time-Info Section: window/final time and the ascendant line
          //* (Figma `319:1709`).
          Text(
            proposedTime.formattedTime,
            style: body.text2.semibold.copyWith(
              color: colors.text.darkBlue.primary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            l10n.rectificationQaResultAscendantLabel(proposedTime.ascSign),
            style: body.text4.copyWith(
              color: colors.text.darkBlue.primary.withValues(alpha: 0.8),
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          //* Rationale Section (Figma `319:1712`).
          Text(
            proposedTime.rationale,
            style: body.text5.copyWith(color: colors.text.muted),
          ),
          SizedBox(height: AppSpacing.md),
          //* Actions Section: primary Apply / secondary Skip (Figma
          //* `319:1715`).
          Row(
            children: [
              Expanded(
                child: AppButton(
                  buttonKey: RectificationKey.qaResultCardApplyButton,
                  label: l10n.rectificationQaResultApplyButton,
                  size: AppButtonSize.s,
                  onPressed: onApply,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  buttonKey: RectificationKey.qaResultCardSkipButton,
                  label: l10n.rectificationQaResultSkipButton,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.s,
                  onPressed: onSkip,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
