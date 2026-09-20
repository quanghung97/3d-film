import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';

/// Offers a re-run for a user message the assistant never answered.
///
/// A failed generation is withheld from the transcript, so without this the
/// question would sit alone with no explanation and no way forward.
class ConversationGenerationRetryRow extends StatelessWidget {
  /// Creates the retry affordance for [userMessageId].
  const ConversationGenerationRetryRow({
    required this.userMessageId,
    required this.onRetry,
    super.key,
  });

  /// User message whose generation failed.
  final String userMessageId;

  /// Re-runs the failed generation.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Semantics(
      container: true,
      liveRegion: true,
      label: l10n.conversationDetailGenerationFailed,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.conversationDetailGenerationFailed,
                style: typography.body.text5Intrinsic.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
              SizedBox(height: 4.h),
              AppButton(
                label: l10n.conversationDetailRetryGeneration,
                onPressed: onRetry,
                size: AppButtonSize.s,
                variant: AppButtonVariant.link,
                buttonKey: ConversationDetailKey.generationRetry(userMessageId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
