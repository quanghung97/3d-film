import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Compact AM/PM selector paired with the time wheels.
class AppTimePickerPeriodToggle extends StatelessWidget {
  const AppTimePickerPeriodToggle({
    required this.selected,
    required this.onChanged,
    this.amKey,
    this.pmKey,
    super.key,
  });

  final AppTimePickerPeriod selected;
  final ValueChanged<AppTimePickerPeriod> onChanged;
  final Key? amKey;
  final Key? pmKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      container: true,
      label: l10n.onboardingTimePickerPeriod,
      value: selected.displayName(l10n),
      child: SizedBox(
        width: 89.r,
        height: 30.r,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PeriodOption(
              optionKey: amKey ?? AppTimePickerKey.amOption,
              label: AppTimePickerPeriod.am.displayName(l10n),
              selected: selected == AppTimePickerPeriod.am,
              width: 43,
              onTap: () => onChanged(AppTimePickerPeriod.am),
            ),
            SizedBox(width: 4.r),
            _PeriodOption(
              optionKey: pmKey ?? AppTimePickerKey.pmOption,
              label: AppTimePickerPeriod.pm.displayName(l10n),
              selected: selected == AppTimePickerPeriod.pm,
              width: 42,
              onTap: () => onChanged(AppTimePickerPeriod.pm),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodOption extends StatelessWidget {
  const _PeriodOption({
    required this.optionKey,
    required this.label,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final Key optionKey;
  final String label;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final radius = BorderRadius.circular(AppRadius.xs);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          key: optionKey,
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            width: width.r,
            height: 30.r,
            decoration: BoxDecoration(
              color: selected
                  ? colors.action.secondaryTint.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: radius,
              border: selected
                  ? null
                  : Border.all(
                      color: colors.text.onOverlaySecondary.withValues(
                        alpha: 0.4,
                      ),
                    ),
            ),
            child: Center(
              child: Text(
                label,
                style: typography.body.compact.copyWith(
                  color: selected
                      ? colors.text.onPrimary
                      : colors.text.onPrimary,
                  fontSize: 14.sp,
                  height: 17.92 / 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
