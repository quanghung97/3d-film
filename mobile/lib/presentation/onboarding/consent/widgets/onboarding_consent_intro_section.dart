import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

/// Introductory title, divider and explanation for the consent card.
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
          l10n.onboardingConsentCardTitle,
          style: typography.body.text1.copyWith(color: colors.text.onPrimary),
        ),
        SizedBox(height: 16.h),
        Divider(height: 1, thickness: 1, color: colors.border.secondary),
        SizedBox(height: 16.h),
        Text(
          l10n.onboardingConsentDescription,
          key: OnboardingKey.consentDescription,
          style: typography.body.text4.copyWith(
            color: colors.text.secondary,
            height: 1.2.h,
          ),
        ),
      ],
    );
  }
}
