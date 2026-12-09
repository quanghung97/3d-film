import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/shared/utils/app_utils.dart';

/// Terms of Service and Privacy Policy links shown below the acknowledgement.
class OnboardingConsentTermsSection extends StatelessWidget {
  const OnboardingConsentTermsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Text.rich(
      TextSpan(
        text: l10n.onboardingConsentReadOur,
        style: typography.body.text5Intrinsic128.copyWith(
          color: colors.text.onOverlaySecondary,
        ),
        children: [
          _consentGradientLink(
            l10n.onboardingTermsOfService,
            typography.body.text5Intrinsic128,
            linkKey: OnboardingKey.consentTermsLink,
            gradientKey: OnboardingKey.consentTermsGradient,
            onTap: () => AppUtils.openUrl(AppConstants.termsOfServiceLink),
          ),
          TextSpan(text: l10n.onboardingConsentAnd),
          _consentGradientLink(
            l10n.onboardingPrivacyPolicy,
            typography.body.text5Intrinsic128,
            linkKey: OnboardingKey.consentPrivacyLink,
            gradientKey: OnboardingKey.consentPrivacyGradient,
            onTap: () => AppUtils.openUrl(AppConstants.privacyPolicyLink),
          ),
        ],
      ),
      key: OnboardingKey.consentTerms,
    );
  }
}

WidgetSpan _consentGradientLink(
  String text,
  TextStyle textStyle, {
  required Key linkKey,
  required Key gradientKey,
  required VoidCallback onTap,
}) => WidgetSpan(
  alignment: PlaceholderAlignment.baseline,
  baseline: TextBaseline.alphabetic,
  child: GestureDetector(
    key: linkKey,
    onTap: onTap,
    child: ShaderMask(
      key: gradientKey,
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) =>
          AppColors.termsPrivacyGradient.createShader(bounds),
      child: Text(
        text,
        style: textStyle.copyWith(
          color: Colors.white,
          decoration: TextDecoration.underline,
          decorationColor: Colors.white,
        ),
      ),
    ),
  ),
);
