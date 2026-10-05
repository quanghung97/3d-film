import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// One row of Screen E8's `selectable-deck` (Figma `selectable-time`
/// component set, `2174:25300`), parameterised by the component's own
/// properties (`Time`/`Description`/`Confidence` from [proposedTime],
/// `State` from [selected]) rather than forked into two widget classes.
///
/// Both states share the `#363636` -> `#161616` fill; only the stroke, the
/// selector dot, and the three text colours change.
class RectificationTimeOption extends StatelessWidget {
  const RectificationTimeOption({
    required this.proposedTime,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final ProposedTime proposedTime;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    // Figma `2174:24839` (selected) keeps the time in plain white and dims
    // the description/confidence; `2174:24840` (unselected) raises the time
    // to the yellow accent and keeps the rest at full white.
    final timeColor = selected
        ? colors.text.base.white
        : colors.text.yellow.primary;
    final secondaryColor = selected
        ? colors.text.base.whiteSecondary
        : colors.text.base.white;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        selected: selected,
        button: true,
        child: Container(
          // A minimum, not a fixed height: the Figma spec is 72, but a
          // hard height forces an overflow whenever font metrics need a
          // touch more than that (long text-scale, a wide locale's
          // rationale copy) — grow instead of clipping.
          constraints: BoxConstraints(minHeight: 72.r),
          padding: EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: AppGradients.selectableRowBackground,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(
              color: selected
                  ? colors.stroke.strokeColor3
                  : colors.border.faint,
            ),
          ),
          child: Row(
            children: [
              _SelectorCircle(selected: selected),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      proposedTime.formattedTime,
                      style: body.text3Intrinsic.medium.copyWith(
                        color: timeColor,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      proposedTime.rationale,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body.text4Intrinsic.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                l10n.rectificationSwapConfidenceLabel(
                  proposedTime.confidenceScore,
                ),
                style: body.text5Intrinsic128.medium.copyWith(
                  color: secondaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 20dp radio indicator: filled (outer ring + inner dot) when
/// [selected], hollow otherwise — Figma's `selector-circle` (`725:6301`
/// selected / `725:6294` unselected).
class _SelectorCircle extends StatelessWidget {
  const _SelectorCircle({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final ringColor = selected ? colors.border.strong : colors.icon.secondary;

    return Container(
      width: 20.r,
      height: 20.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: 2.r),
      ),
      child: selected
          ? Container(
              width: 10.r,
              height: 10.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.border.strong,
              ),
            )
          : null,
    );
  }
}
