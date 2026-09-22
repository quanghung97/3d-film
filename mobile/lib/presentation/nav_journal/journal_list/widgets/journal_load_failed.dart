import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Recoverable load failure for the Chronicle List / Time Wheel.
///
/// Both surfaces previously rendered nothing at all on failure, so an ordinary
/// network error left a blank body with no way out. An idle re-lock does NOT
/// come here — that raises `unlockRequired` and routes to the PIN screen.
class JournalLoadFailed extends StatelessWidget {
  const JournalLoadFailed({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    required this.retryButtonKey,
    super.key,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  final Key retryButtonKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text4Intrinsic.copyWith(
              color: colors.text.base.whiteSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          AppButton(
            buttonKey: retryButtonKey,
            label: retryLabel,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
