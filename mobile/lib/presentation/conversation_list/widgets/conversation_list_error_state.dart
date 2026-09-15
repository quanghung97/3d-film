import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/conversation_list/keys/conversation_list_key.dart';

/// The reusable conversation-list error visual.
class ConversationListErrorState extends StatelessWidget {
  const ConversationListErrorState({
    required this.title,
    required this.description,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  final String title;
  final String description;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return KeyedSubtree(
      key: ConversationListKey.errorState,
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
                  title,
                  key: ConversationListKey.errorTitle,
                  textAlign: TextAlign.center,
                  style: typography.body.text1.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                Text(
                  description,
                  key: ConversationListKey.errorDescription,
                  textAlign: TextAlign.center,
                  style: typography.body.text4Intrinsic.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                ),
                SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: retryLabel,
                  onPressed: onRetry,
                  size: AppButtonSize.l,
                  buttonKey: ConversationListKey.retryButton,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
