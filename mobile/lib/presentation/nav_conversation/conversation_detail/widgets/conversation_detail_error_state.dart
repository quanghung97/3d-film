import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';

/// Full-page error used only when no cached Conversation can be shown.
class ConversationDetailErrorState extends StatelessWidget {
  /// Creates the detail load error surface.
  const ConversationDetailErrorState({required this.onRetry, super.key});

  /// Retries the route's authoritative load.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    return KeyedSubtree(
      key: ConversationDetailKey.loadError,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xxl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 358.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.conversationDetailLoadErrorTitle,
                  textAlign: TextAlign.center,
                  style: typography.body.text1.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                Text(
                  l10n.conversationDetailLoadErrorDescription,
                  textAlign: TextAlign.center,
                  style: typography.body.text4Intrinsic.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                ),
                SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: l10n.conversationDetailRetry,
                  onPressed: onRetry,
                  size: AppButtonSize.l,
                  buttonKey: ConversationDetailKey.loadErrorRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
