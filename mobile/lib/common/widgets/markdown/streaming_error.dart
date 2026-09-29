import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Palette for the surfaces that host [StreamingErrorWidget].
enum StreamingErrorSurface {
  /// Light content surfaces such as the Life Map reading card.
  light,

  /// Dark Conversation assistant bubble.
  conversationDark,
}

class StreamingErrorWidget extends StatelessWidget {
  const StreamingErrorWidget({
    required this.onRetry,
    required this.surface,
    this.errorKey,
    this.retryKey,
    super.key,
  });

  /// Optional retry action; absent when another row owns retry.
  final VoidCallback? onRetry;

  /// Semantic palette for the hosting surface.
  final StreamingErrorSurface surface;

  final Key? errorKey;
  final Key? retryKey;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final isDark = surface == StreamingErrorSurface.conversationDark;
    final titleColor = isDark ? colors.text.base.white : colors.text.onPrimary;
    final descriptionColor = isDark
        ? colors.text.base.whiteSecondary
        : colors.text.secondary;

    return DecoratedBox(
      key: errorKey ?? AppStreamingMarkdownV2Key.error,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isDark ? 12.h : 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: isDark
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Text(
              isDark
                  ? l10n.conversationDetailGenerationFailed
                  : l10n.contentReadingLoadFailedTitle,
              textAlign: isDark ? TextAlign.start : TextAlign.center,
              style: typography.body.text3.medium.copyWith(color: titleColor),
            ),
            8.verticalSpace,
            Text(
              isDark
                  ? l10n.conversationDetailIncomplete
                  : l10n.contentReadingLoadFailedDescription,
              textAlign: isDark ? TextAlign.start : TextAlign.center,
              style: typography.body.text4Intrinsic.copyWith(
                color: descriptionColor,
              ),
            ),
            16.verticalSpace,
            if (onRetry != null)
              AppButton(
                label: l10n.tryAgain,
                onPressed: onRetry,
                size: AppButtonSize.s,
                variant: AppButtonVariant.link,
                buttonKey: retryKey ?? AppStreamingMarkdownV2Key.errorRetry,
                textColor: isDark ? colors.text.accent : colors.status.error,
              ),
          ],
        ),
      ),
    );
  }
}
