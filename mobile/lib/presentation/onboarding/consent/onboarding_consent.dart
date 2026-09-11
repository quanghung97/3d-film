import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/consent/widgets/onboarding_consent_card.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// Final onboarding page where the user accepts the calculation disclaimer.
class OnboardingConsent extends StatelessWidget {
  const OnboardingConsent({
    required this.step,
    required this.totalSteps,
    required this.accepted,
    required this.onAcceptedChanged,
    super.key,
  });

  final int step;
  final int totalSteps;
  final bool accepted;
  final ValueChanged<bool> onAcceptedChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingConsentTitle,
        ),
        67.verticalSpace,
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: OnboardingConsentCard(
              accepted: accepted,
              onAcceptedChanged: onAcceptedChanged,
            ),
          ),
        ),
      ],
    );
  }
}
