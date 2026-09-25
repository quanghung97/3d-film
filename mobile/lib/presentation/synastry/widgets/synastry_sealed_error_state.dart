import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// F-06's open-failed visual, mirroring `SynastryLettersErrorState`'s layout
/// and typography for the same feature.
class SynastrySealedErrorState extends StatelessWidget {
  const SynastrySealedErrorState({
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
    final typography = context.textTheme;

    return KeyedSubtree(
      key: SynastryKey.sealedError,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: typography.body.text3Intrinsic.semibold.copyWith(
                color: colors.text.base.white,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              description,
              textAlign: TextAlign.center,
              style: typography.body.text5Intrinsic128.copyWith(
                color: colors.text.base.whiteSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            AppButton(
              label: retryLabel,
              onPressed: onRetry,
              variant: AppButtonVariant.link,
              buttonKey: SynastryKey.sealedRetryButton,
            ),
          ],
        ),
      ),
    );
  }
}
