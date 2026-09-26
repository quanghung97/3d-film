import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class StreamingErrorWidget extends StatelessWidget {
  const StreamingErrorWidget({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.only(top: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.contentReadingLoadFailedTitle,
            textAlign: TextAlign.center,
            style: typography.body.text3.medium.copyWith(
              color: colors.text.onPrimary,
            ),
          ),
          8.verticalSpace,
          Text(
            l10n.contentReadingLoadFailedDescription,
            textAlign: TextAlign.center,
            style: typography.body.text4Intrinsic.copyWith(
              color: colors.text.secondary,
            ),
          ),
          16.verticalSpace,
          GestureDetector(
            onTap: onRetry,
            child: Text(
              l10n.tryAgain,
              style: typography.body.text3.medium.copyWith(
                color: colors.status.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
