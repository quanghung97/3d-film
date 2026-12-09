import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/input/app_input.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/profile/onboarding_profile_options.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_option_chip.dart';

class OnboardingProfileCard extends StatelessWidget {
  const OnboardingProfileCard({
    required this.name,
    required this.gender,
    required this.onNameChanged,
    required this.onGenderChanged,
    super.key,
  });

  final String name;
  final Gender? gender;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<Gender?> onGenderChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    ScreenUtilPlus.of(context);
    return Padding(
      key: OnboardingKey.profileCard,
      padding: EdgeInsets.all(9.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          //* Name Section: Collects the user's display name.
          AppInput(
            onDarkSurface: true,
            initialValue: name,
            fieldKey: OnboardingKey.nameField,
            placeholder: l10n.onboardingNamePlaceholder,
            onChanged: onNameChanged,
          ),
          SizedBox(height: 16.h),
          //* Gender Section: Selects one gender option.
          Text(
            l10n.onboardingGender,
            style: context.textTheme.body.text4Intrinsic.copyWith(
              color: context.appColors.text.onOverlay,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final option in Gender.values)
                _genderOption(
                  option,
                  l10n,
                  _genderOptionWidth(option),
                  gender,
                  onGenderChanged,
                ),
            ],
          ),
        ],
      ),
    );
  }

  double _genderOptionWidth(Gender value) => switch (value) {
    Gender.male => 65,
    Gender.female => 79,
    Gender.other => 73,
    Gender.preferNotToSay => 148,
  };

  Widget _genderOption(
    Gender value,
    AppLocalizations l10n,
    double width,
    Gender? selected,
    ValueChanged<Gender?> onChanged,
  ) => OnboardingProfileOptionChip(
    onDarkSurface: true,
    optionKey: OnboardingKey.genderOption(value.optionKey),
    semanticsKey: OnboardingKey.genderOptionSemantics(value.optionKey),
    label: value.displayName(l10n),
    width: width,
    selected: value == selected,
    onTap: () => onChanged(selected == value ? null : value),
  );
}
