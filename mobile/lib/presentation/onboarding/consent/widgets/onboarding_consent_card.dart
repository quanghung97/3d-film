import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/presentation/onboarding/consent/widgets/onboarding_consent_acknowledgement_section.dart';
import 'package:lifelight/presentation/onboarding/consent/widgets/onboarding_consent_intro_section.dart';
import 'package:lifelight/presentation/onboarding/consent/widgets/onboarding_consent_terms_section.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

/// Card shell that composes the consent sections.
class OnboardingConsentCard extends StatelessWidget {
  const OnboardingConsentCard({
    required this.accepted,
    required this.onAcceptedChanged,
    super.key,
  });

  final bool accepted;
  final ValueChanged<bool> onAcceptedChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: OnboardingKey.consentCard,
      width: double.infinity,
      height: 388.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned.fill(
            child: Container(
              padding: EdgeInsets.fromLTRB(24.w, 54.h, 24.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const OnboardingConsentIntroSection(),
                  SizedBox(height: 16.h),
                  OnboardingConsentAcknowledgementSection(
                    accepted: accepted,
                    onAcceptedChanged: onAcceptedChanged,
                  ),
                  SizedBox(height: 14.h),
                  const OnboardingConsentTermsSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
