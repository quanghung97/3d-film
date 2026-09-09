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
    required this.gender,
    required this.sexualOrientation,
    required this.onNameChanged,
    required this.onGenderChanged,
    required this.onOrientationChanged,
    super.key,
  });

  final Gender gender;
  final SexualOrientation sexualOrientation;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<Gender> onGenderChanged;
  final ValueChanged<SexualOrientation> onOrientationChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      key: OnboardingKey.profileCard,
      width: double.infinity,
      height: 571.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg(active: true)),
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
                        _genderOption(
                          Gender.female,
                          l10n,
                          79,
                          gender,
                          onGenderChanged,
                        ),
                        _genderOption(
                          Gender.male,
                          l10n,
                          65,
                          gender,
                          onGenderChanged,
                        ),
                        _genderOption(
                          Gender.preferNotToSay,
                          l10n,
                          148,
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
                        _orientationOption(
                          SexualOrientation.straight,
                          l10n,
                          86,
                          sexualOrientation,
                          onOrientationChanged,
                        ),
                        _orientationOption(
                          SexualOrientation.gayLesbian,
                          l10n,
                          118,
                          sexualOrientation,
                          onOrientationChanged,
                        ),
                        _orientationOption(
                          SexualOrientation.bisexual,
                          l10n,
                          88,
                          sexualOrientation,
                          onOrientationChanged,
                        ),
                        _orientationOption(
                          SexualOrientation.heterosexuality,
                          l10n,
                          138,
                          sexualOrientation,
                          onOrientationChanged,
                        ),
                        _orientationOption(
                          SexualOrientation.homosexuality,
                          l10n,
                          132,
                          sexualOrientation,
                          onOrientationChanged,
                        ),
                        _orientationOption(
                          SexualOrientation.bisexuality,
                          l10n,
                          105,
                          sexualOrientation,
                          onOrientationChanged,
                        ),
                        _orientationOption(
                          SexualOrientation.asexuality,
                          l10n,
                          101,
                          sexualOrientation,
                          onOrientationChanged,
                        ),
                        _orientationOption(
                          SexualOrientation.preferNotToSay,
                          l10n,
                          143,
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

  Widget _genderOption(
    Gender value,
    AppLocalizations l10n,
    double width,
    Gender selected,
    ValueChanged<Gender> onChanged,
  ) => OnboardingProfileOptionChip(
    key: OnboardingKey.genderOption(value.name),
    label: value.displayName(l10n),
    width: width,
    selected: value == selected,
    onTap: () => onChanged(value),
  );

  Widget _orientationOption(
    SexualOrientation value,
    AppLocalizations l10n,
    double width,
    SexualOrientation selected,
    ValueChanged<SexualOrientation> onChanged,
  ) => OnboardingProfileOptionChip(
    key: OnboardingKey.orientationOption(value.name),
    label: value.displayName(l10n),
    width: width,
    selected: value == selected,
    onTap: () => onChanged(value),
  );
}
