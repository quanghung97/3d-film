import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E8's free-swap-window promo box (Figma `321:1833`): a static
/// label over the `G-05` hour-granular countdown value.
class RectificationSwapCountdown extends StatelessWidget {
  const RectificationSwapCountdown({required this.remaining, super.key});

  /// Days/hours remaining, from `RectificationFreeSwapCountdownX
  /// .freeSwapRemaining` — a dumb display widget, no clock access of its
  /// own so it stays deterministically testable.
  final ({int days, int hours}) remaining;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.overlay,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: colors.border.strong.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Assets.icons.iconSwapCountdown.svg(width: 16.r, height: 16.r),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.rectificationSwapCountdownLabel,
                style: body.text4.medium.copyWith(
                  color: colors.text.yellow.primary,
                ),
              ),
            ),
            Text(
              l10n.rectificationSwapCountdownValue(
                remaining.days,
                remaining.hours,
              ),
              key: RectificationKey.swapCountdown,
              style: body.text5.copyWith(color: colors.text.yellow.primary),
            ),
          ],
        ),
      ),
    );
  }
}
