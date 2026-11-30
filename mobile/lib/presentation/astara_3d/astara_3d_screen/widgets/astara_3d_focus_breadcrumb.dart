import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

typedef Astara3dFocusBreadcrumbStep = ({
  String? targetId,
  String label,
  String semanticLabel,
});

/// Compact navigation steps kept over the interactive 3D scene.
class Astara3dFocusBreadcrumb extends StatelessWidget {
  const Astara3dFocusBreadcrumb({
    required this.steps,
    required this.onSelect,
    super.key,
  });

  final List<Astara3dFocusBreadcrumbStep> steps;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final colors = context.appColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < steps.length; index++) ...[
            if (index > 0) ...[
              SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right_rounded,
                size: 12.r,
                color: colors.text.base.white.withValues(alpha: 0.58),
              ),
              SizedBox(width: AppSpacing.xs),
            ],
            _FocusStepChip(
              step: steps[index],
              isCurrent: index == steps.length - 1,
              colors: colors,
              onTap: index == steps.length - 1
                  ? null
                  : () => onSelect(steps[index].targetId),
            ),
          ],
        ],
      ),
    );
  }
}

class _FocusStepChip extends StatelessWidget {
  const _FocusStepChip({
    required this.step,
    required this.isCurrent,
    required this.colors,
    required this.onTap,
  });

  final Astara3dFocusBreadcrumbStep step;
  final bool isCurrent;
  final AppColors colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: isCurrent,
    label: step.semanticLabel,
    onTap: onTap,
    child: Tooltip(
      message: step.semanticLabel,
      child: Material(
        color: isCurrent
            ? colors.text.yellow.primary.withValues(alpha: 0.18)
            : const Color(0xff080c1e).withValues(alpha: 0.76),
        shape: StadiumBorder(
          side: BorderSide(
            color: isCurrent
                ? colors.text.yellow.primary.withValues(alpha: 0.72)
                : colors.text.base.white.withValues(alpha: 0.22),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Astara3dKey.focusStep(step.targetId ?? 'overview'),
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 40.h, minWidth: 40.w),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Center(
                child: Text(
                  step.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.body.text5Intrinsic.copyWith(
                    color: colors.text.base.white,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
