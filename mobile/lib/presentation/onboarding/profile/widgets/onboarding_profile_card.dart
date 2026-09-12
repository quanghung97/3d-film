import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile_options.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_option_chip.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_section.dart';

class OnboardingProfileCard extends StatelessWidget {
  const OnboardingProfileCard({
    required this.name,
    required this.gender,
    required this.sexualOrientation,
    required this.onNameChanged,
    required this.onGenderChanged,
    required this.onOrientationChanged,
    super.key,
  });

  final String name;
  final Gender? gender;
  final SexualOrientation? sexualOrientation;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<Gender?> onGenderChanged;
  final ValueChanged<SexualOrientation?> onOrientationChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      key: OnboardingKey.profileCard,
      width: double.infinity,
      height: 571.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: 32.h, left: 24.w, right: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //* Name Section: collects the user's display name.
                  OnboardingProfileSection(
                    label: l10n.onboardingYourName,
                    spacing: 10,
                    child: AppInput(
                      initialValue: name,
                      fieldKey: OnboardingKey.nameField,
                      placeholder: l10n.onboardingNamePlaceholder,
                      onChanged: onNameChanged,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  //* Gender Section: selects one gender option.
                  OnboardingProfileSection(
                    label: l10n.onboardingGender,
                    child: Wrap(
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
                  ),
                  SizedBox(height: 16.h),
                  //* Sexual Orientation Section: selects one orientation option.
                  OnboardingProfileSection(
                    label: l10n.onboardingSexualOrientation,
                    child: Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (final option in SexualOrientation.values)
                          _orientationOption(
                            option,
                            l10n,
                            _orientationOptionWidth(option),
                            sexualOrientation,
                            onOrientationChanged,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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

  double _orientationOptionWidth(SexualOrientation value) => switch (value) {
    SexualOrientation.heterosexual => 138,
    SexualOrientation.homosexual => 132,
    SexualOrientation.bisexual => 105,
    SexualOrientation.queer => 80,
    SexualOrientation.other => 73,
    SexualOrientation.preferNotToSay => 143,
  };

  Widget _genderOption(
    Gender value,
    AppLocalizations l10n,
    double width,
    Gender? selected,
    ValueChanged<Gender?> onChanged,
  ) => OnboardingProfileOptionChip(
    optionKey: OnboardingKey.genderOption(value.optionKey),
    semanticsKey: OnboardingKey.genderOptionSemantics(value.optionKey),
    label: value.displayName(l10n),
    width: width,
    selected: value == selected,
    onTap: () => onChanged(selected == value ? null : value),
  );

  Widget _orientationOption(
    SexualOrientation value,
    AppLocalizations l10n,
    double width,
    SexualOrientation? selected,
    ValueChanged<SexualOrientation?> onChanged,
  ) => OnboardingProfileOptionChip(
    optionKey: OnboardingKey.orientationOption(value.optionKey),
    semanticsKey: OnboardingKey.orientationOptionSemantics(value.optionKey),
    label: value.displayName(l10n),
    width: width,
    selected: value == selected,
    onTap: () => onChanged(selected == value ? null : value),
  );
}
