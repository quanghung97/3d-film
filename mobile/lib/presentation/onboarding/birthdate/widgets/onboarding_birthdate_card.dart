import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/date_picker/app_date_picker.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

/// Displays the framed birthdate card and its wheel picker.
class OnboardingBirthDateCard extends StatelessWidget {
  const OnboardingBirthDateCard({
    required this.birthDate,
    required this.onBirthDateChanged,
    super.key,
  });

  /// Date currently displayed by the picker.
  final DateTime birthDate;

  /// Callback invoked after the picker selects a new date.
  final ValueChanged<DateTime> onBirthDateChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    const lineColor = Color(0xFFD2C5B3);

    return SizedBox(
      key: OnboardingKey.birthDateCard,
      width: double.infinity,
      height: 343.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: 32.h, left: 24.w, right: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //* Birthdate Card Title Section: Names the birthdate card.
                  Text(
                    l10n.onboardingBirthDateCardTitle,
                    key: OnboardingKey.birthDateCardTitle,
                    style: typography.title.medium.copyWith(
                      color: context.appColors.text.onPrimary,
                      fontSize: 20.sp,
                      height: 25.6 / 20,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 16.36.h),
                  const Divider(height: 1, thickness: 1, color: lineColor),
                  SizedBox(height: 16.36.h),
                  //* Birthdate Picker Section: Selects day, month and year.
                  AppDatePicker(
                    key: OnboardingKey.birthDateDatePicker,
                    initialDate: birthDate,
                    onChanged: onBirthDateChanged,
                    dayWheelKey: OnboardingKey.birthDateDayWheel,
                    monthWheelKey: OnboardingKey.birthDateMonthWheel,
                    yearWheelKey: OnboardingKey.birthDateYearWheel,
                    daySelectedValueKey: OnboardingKey.birthDateDayValue,
                    monthSelectedValueKey: OnboardingKey.birthDateMonthValue,
                    yearSelectedValueKey: OnboardingKey.birthDateYearValue,
                  ),
                  SizedBox(height: 16.36.h),
                  const Divider(height: 1, thickness: 1, color: lineColor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
