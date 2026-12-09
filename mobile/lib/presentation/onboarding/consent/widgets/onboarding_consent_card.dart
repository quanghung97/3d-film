import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/presentation/onboarding/consent/widgets/onboarding_consent_acknowledgement_section.dart';
import 'package:astara/presentation/onboarding/consent/widgets/onboarding_consent_intro_section.dart';
import 'package:astara/presentation/onboarding/consent/widgets/onboarding_consent_terms_section.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Composes the consent copy, acknowledgement, and policy links.
class OnboardingConsentCard extends StatelessWidget {
  const OnboardingConsentCard({
    required this.accepted,
    required this.onAcceptedChanged,
    super.key,
  });
  final bool accepted;
  final ValueChanged<bool> onAcceptedChanged;

  @override
  Widget build(BuildContext context) => Column(
    key: OnboardingKey.consentCard,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const OnboardingConsentIntroSection(),
      SizedBox(height: 12.h),
      OnboardingConsentAcknowledgementSection(
        accepted: accepted,
        onAcceptedChanged: onAcceptedChanged,
      ),
      SizedBox(height: 12.h),
      const OnboardingConsentTermsSection(),
    ],
  );
}
