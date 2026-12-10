import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Introductory eyebrow, title, and explanation for the consent step.
class OnboardingConsentIntroSection extends StatelessWidget {
  const OnboardingConsentIntroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingConsentTitle,
          key: OnboardingKey.title,
          style: typography.body.text4Mono.copyWith(
            color: colors.text.onOverlay,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          l10n.onboardingConsentCardTitle,
          style: typography.body.text1Intrinsic.copyWith(
            color: colors.text.onOverlay,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          l10n.onboardingConsentDescription,
          key: OnboardingKey.consentDescription,
          style: typography.body.text4Intrinsic.copyWith(
            color: colors.text.onOverlaySecondary,
          ),
        ),
      ],
    );
  }
}
