import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_card.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';
import 'onboarding_profile_options.dart';

export 'onboarding_profile_options.dart';

class OnboardingProfile extends StatelessWidget {
  const OnboardingProfile({
    required this.step,
    required this.totalSteps,
    required this.name,
    required this.gender,
    required this.sexualOrientation,
    required this.onNameChanged,
    required this.onGenderChanged,
    required this.onOrientationChanged,
    super.key,
  });

  final int step;
  final int totalSteps;
  final String name;
  final Gender? gender;
  final SexualOrientation? sexualOrientation;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<Gender?> onGenderChanged;
  final ValueChanged<SexualOrientation?> onOrientationChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingProfileTitle,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: OnboardingProfileCard(
              name: name,
              gender: gender,
              sexualOrientation: sexualOrientation,
              onNameChanged: onNameChanged,
              onGenderChanged: onGenderChanged,
              onOrientationChanged: onOrientationChanged,
            ),
          ),
        ),
      ],
    );
  }
}
