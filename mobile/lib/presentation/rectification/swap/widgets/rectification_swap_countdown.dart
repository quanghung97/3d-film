import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/shared/utils/app_utils.dart';

/// Screen E8's free-swap-window promo box (Figma `321:1833`): a static
/// label over the `G-05` day-only countdown value (Option B).
class RectificationSwapCountdown extends StatefulWidget {
  const RectificationSwapCountdown({required this.endTime, super.key});

  /// Days remaining, from `RectificationFreeSwapCountdownX
  /// .freeSwapDaysRemaining` — a dumb display widget, no clock access of its
  /// own so it stays deterministically testable.
  final DateTime endTime;

  @override
  State<RectificationSwapCountdown> createState() =>
      _RectificationSwapCountdownState();
}

class _RectificationSwapCountdownState
    extends State<RectificationSwapCountdown> {
  Timer? _timer;
  late final ValueNotifier<Duration> _diffTimeNotifier;

  @override
  void initState() {
    super.initState();
    _diffTimeNotifier = ValueNotifier(
      widget.endTime.difference(DateTime.now()),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _diffTimeNotifier.value = widget.endTime.difference(DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _diffTimeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return ValueListenableBuilder(
      valueListenable: _diffTimeNotifier,
      builder: (context, value, child) {
        if (value.isNegative) {
          return 42.verticalSpace;
        }

        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface.overlay,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(
              color: colors.border.strong.withValues(alpha: 0.15),
            ),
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
                  AppUtils.formatFreeSwapRemaining(value, l10n),
                  key: RectificationKey.swapCountdown,
                  style: body.text5.copyWith(color: colors.text.yellow.primary),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
