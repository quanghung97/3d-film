import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_card.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';
import 'onboarding_profile_options.dart';

export 'onboarding_profile_options.dart';

class OnboardingProfile extends StatelessWidget {
  const OnboardingProfile({
    required this.step,
    required this.totalSteps,
    required this.name,
    required this.gender,
    required this.onNameChanged,
    required this.onGenderChanged,
    super.key,
  });

  final int step;
  final int totalSteps;
  final String name;
  final Gender? gender;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<Gender?> onGenderChanged;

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
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: OnboardingProfileCard(
                    name: name,
                    gender: gender,
                    onNameChanged: onNameChanged,
                    onGenderChanged: onGenderChanged,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
