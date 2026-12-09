import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/time_picker/app_time_picker.dart';
import 'package:astara/common/widgets/time_picker/app_time_picker_tone.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Exact birth-time explanation and picker for onboarding.
class OnboardingBirthTimePickerCard extends StatelessWidget {
  const OnboardingBirthTimePickerCard({
    required this.birthTime,
    required this.onTimeChanged,
    super.key,
  });

  final TimeOfDay birthTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      key: OnboardingKey.birthTimePickerCard,
      padding: EdgeInsets.fromLTRB(16.w, 120.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          //* Birth Time Explanation Section: Explain why exact time matters.
          Text(
            l10n.onboardingBirthTimePickerDescription,
            key: OnboardingKey.birthTimePickerDescription,
            style: context.textTheme.body.text4Intrinsic.copyWith(
              color: context.appColors.text.onOverlay,
            ),
          ),
          SizedBox(height: 12.h),
          //* Birth Time Picker Section: Choose a precise hour and minute.
          AppTimePicker(
            initialTime: birthTime,
            tone: AppTimePickerTone.dark,
            showPeriod: true,
            amOptionKey: OnboardingKey.birthTimePickerAmOption,
            pmOptionKey: OnboardingKey.birthTimePickerPmOption,
            hourWheelKey: OnboardingKey.birthTimePickerHourWheel,
            minuteWheelKey: OnboardingKey.birthTimePickerMinuteWheel,
            hourSelectedValueKey: OnboardingKey.birthTimePickerHourValue,
            minuteSelectedValueKey: OnboardingKey.birthTimePickerMinuteValue,
            onChanged: onTimeChanged,
          ),
        ],
      ),
    );
  }
}
