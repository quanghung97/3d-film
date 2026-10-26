import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
import 'package:lifelight/presentation/onboarding/birth_time/widgets/onboarding_unknown_time_dialog.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

/// Figma-mapped content card for onboarding's exact birth-time step.
class OnboardingBirthTimePickerCard extends StatelessWidget {
  const OnboardingBirthTimePickerCard({
    required this.birthTime,
    required this.knowledge,
    required this.onTimeChanged,
    required this.onUnknownSelected,
    super.key,
  });

  final TimeOfDay birthTime;
  final BirthTimeKnowledge knowledge;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final VoidCallback onUnknownSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      key: OnboardingKey.birthTimePickerCard,
      width: double.infinity,
      height: 549.h,
      child: Padding(
        padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 24.h),
        child: Column(
          children: [
            SizedBox(height: 63.h),
            SizedBox(
              width: double.infinity,
              height: 399.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const AppDialogBg(),
                  Padding(
                    padding: EdgeInsets.only(
                      left: 24.w,
                      top: 32.h,
                      right: 24.w,
                      bottom: 32.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        //* Birth Time Explanation: Explains why exact time matters.
                        SizedBox(
                          height: 51.h,
                          child: Text(
                            l10n.onboardingBirthTimePickerDescription,
                            key: OnboardingKey.birthTimePickerDescription,
                            style: AppTypography.of(context).body.regular
                                .copyWith(
                                  color: const Color(0xFF6B675E),
                                  fontSize: 14.sp,
                                  height: 16.954 / 14,
                                ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        const SizedBox(
                          height: 1,
                          child: ColoredBox(color: Color(0xFFD2BFA1)),
                        ),
                        SizedBox(height: 16.h),
                        //* Exact Birth Time Section: Smooth 24-hour hour/minute wheels.
                        AppTimePicker(
                          initialTime: birthTime,
                          hourWheelKey: OnboardingKey.birthTimePickerHourWheel,
                          minuteWheelKey:
                              OnboardingKey.birthTimePickerMinuteWheel,
                          hourSelectedValueKey:
                              OnboardingKey.birthTimePickerHourValue,
                          minuteSelectedValueKey:
                              OnboardingKey.birthTimePickerMinuteValue,
                          onChanged: onTimeChanged,
                        ),
                        SizedBox(height: 16.h),
                        //* Uncertain Birth Time Section: Allows the journal-mode branch.
                        _UnknownTimeChip(
                          selected: knowledge == BirthTimeKnowledge.unknown,
                          onTap: () async {
                            if (await OnboardingUnknownTimeDialog.confirm(
                                  context,
                                ) &&
                                context.mounted) {
                              onUnknownSelected();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnknownTimeChip extends StatelessWidget {
  const _UnknownTimeChip({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final radius = BorderRadius.circular(12.r);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: l10n.onboardingBirthTimePickerUnknownTitle,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          key: OnboardingKey.birthTimePickerUnknownChip,
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            height: 79.h,
            decoration: BoxDecoration(
              color: const Color(0xFF131936).withValues(alpha: 0.1),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              borderRadius: radius,
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.onboardingBirthTimePickerUnknownTitle,
                      key: OnboardingKey.birthTimePickerUnknownTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.body.compact.semibold.copyWith(
                        color: const Color(0xFF2D3243),
                        fontSize: 12.sp,
                        height: 15 / 12,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      l10n.onboardingBirthTimePickerUnknownDescription,
                      key: OnboardingKey.birthTimePickerUnknownDescription,
                      maxLines: 2,
                      overflow: TextOverflow.clip,
                      style: typography.body.compact.copyWith(
                        color: const Color(0xFF6B675E),
                        fontSize: 12.sp,
                        height: 15 / 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
