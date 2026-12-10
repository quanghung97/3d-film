import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/date_picker/app_date_picker.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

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
    ScreenUtilPlus.of(context);
    return SizedBox(
      key: OnboardingKey.birthDateCard,
      width: double.infinity,
      height: 204.h,
      child: Center(
        //* Birthdate Picker Section: Selects day, month and year.
        child: AppDatePicker(
          onDarkSurface: true,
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
      ),
    );
  }
}
