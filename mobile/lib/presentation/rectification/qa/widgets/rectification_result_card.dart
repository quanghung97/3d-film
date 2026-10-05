import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E6's terminal result (Figma `2174:25278`): the preliminary
/// recommendation — [proposedTime] is the session's top (highest confidence)
/// candidate — with Apply/Skip actions.
///
/// The redesign renders this as an ordinary assistant bubble with the same
/// `The Priest` label and timestamp as every other turn, rather than the
/// free-standing light card the earlier version drew.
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

    return Column(
      key: RectificationKey.qaResultCard,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.rectificationQaPriestName,
          style: body.text4Intrinsic.medium.copyWith(
            color: colors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        AppMessageBubble(
          alignment: AppMessageBubbleAlignment.assistant,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              //* Label Section: `Kết quả sơ bộ` (Figma `2174:25283`).
              Text(
                l10n.rectificationQaResultLabel,
                style: body.text4Intrinsic.bold.copyWith(
                  color: colors.text.base.white,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              //* Time-Info Section: window/final time over the ascendant
              //* line (Figma `2174:25285`).
              Text(
                proposedTime.formattedTime,
                style: body.text2Intrinsic.semibold.copyWith(
                  color: colors.text.base.white,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Opacity(
                // Figma `2174:25287` carries an 80% layer opacity over the
                // opaque `tx-base-white` fill.
                opacity: 0.8,
                child: Text(
                  l10n.rectificationQaResultAscendantLabel(
                    proposedTime.ascSign,
                  ),
                  style: body.text4Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              //* Rationale Section (Figma `2174:25288`).
              Text(
                proposedTime.rationale,
                style: body.text5Intrinsic128.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              //* Actions Section: primary Apply / secondary Skip (Figma
              //* `2174:25289`).
              Row(
                children: [
                  AppButton(
                    buttonKey: RectificationKey.qaResultCardApplyButton,
                    label: l10n.rectificationQaResultApplyButton,
                    size: AppButtonSize.s,
                    onPressed: onApply,
                  ),
                  SizedBox(width: AppSpacing.md),
                  AppButton(
                    buttonKey: RectificationKey.qaResultCardSkipButton,
                    label: l10n.rectificationQaResultSkipButton,
                    variant: AppButtonVariant.secondary,
                    textColor: colors.text.base.white,
                    size: AppButtonSize.s,
                    onPressed: onSkip,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
