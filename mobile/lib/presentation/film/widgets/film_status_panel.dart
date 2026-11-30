import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';

/// Centered message and retry action for Film's unavailable states.
class FilmStatusPanel extends StatelessWidget {
  /// Creates a localized Film status panel.
  const FilmStatusPanel({
    required this.message,
    required this.messageKey,
    required this.retryLabel,
    required this.onRetry,
    required this.retryKey,
    super.key,
  });

  /// User-facing explanation for the current loading failure or missing chart.
  final String message;

  /// Stable key for the message under test or accessibility inspection.
  final Key messageKey;

  /// Localized label for the retry action.
  final String retryLabel;

  /// Retries the failed chart or WebView request.
  final VoidCallback onRetry;

  /// Stable key attached to the actionable retry control.
  final Key retryKey;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final colors = context.appColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              key: messageKey,
              style: context.textTheme.body.text2.medium.copyWith(
                color: colors.text.base.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.md),
            AppButton(
              label: retryLabel,
              onPressed: onRetry,
              variant: AppButtonVariant.link,
              size: AppButtonSize.s,
              buttonKey: retryKey,
              textColor: colors.text.accent,
            ),
          ],
        ),
      ),
    );
  }
}
