import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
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
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _ConsentCard(
              accepted: accepted,
              onAcceptedChanged: onAcceptedChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _ConsentCard extends StatelessWidget {
  const _ConsentCard({required this.accepted, required this.onAcceptedChanged});

  final bool accepted;
  final ValueChanged<bool> onAcceptedChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return SizedBox(
      key: OnboardingKey.consentCard,
      width: double.infinity,
      height: 388.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24.w, 32.h, 24.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.onboardingConsentCardTitle,
                    style: typography.body.text1.copyWith(
                      color: colors.text.onPrimary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.border.secondary,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    l10n.onboardingConsentDescription,
                    key: OnboardingKey.consentDescription,
                    style: typography.body.text4.copyWith(
                      color: colors.text.secondary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Semantics(
                    container: true,
                    checked: accepted,
                    label: l10n.onboardingConsentAcknowledgement,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: OnboardingKey.consentCheckbox,
                        onTap: () => onAcceptedChanged(!accepted),
                        borderRadius: BorderRadius.circular(4.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ConsentCheckbox(accepted: accepted),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  l10n.onboardingConsentAcknowledgement,
                                  key: OnboardingKey.consentAcknowledgement,
                                  style: typography.body.text4.copyWith(
                                    color: colors.text.secondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text.rich(
                    TextSpan(
                      text: l10n.onboardingConsentReadOur,
                      style: typography.body.text5.copyWith(
                        color: colors.text.secondary,
                      ),
                      children: [
                        TextSpan(
                          text: l10n.onboardingTermsOfService,
                          style: TextStyle(
                            color: colors.text.accent,
                            decoration: TextDecoration.underline,
                            decorationColor: colors.text.accent,
                          ),
                        ),
                        TextSpan(text: l10n.onboardingConsentAnd),
                        TextSpan(
                          text: l10n.onboardingPrivacyPolicy,
                          style: TextStyle(
                            color: colors.text.accent,
                            decoration: TextDecoration.underline,
                            decorationColor: colors.text.accent,
                          ),
                        ),
                      ],
                    ),
                    key: OnboardingKey.consentTerms,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsentCheckbox extends StatelessWidget {
  const _ConsentCheckbox({required this.accepted});

  final bool accepted;

  @override
  Widget build(BuildContext context) {
    final accent = context.appColors.text.accent;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 20.r,
      height: 20.r,
      decoration: BoxDecoration(
        color: accepted ? accent : Colors.transparent,
        border: Border.all(color: accent, width: 2.r),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: accepted
          ? Icon(Icons.check, size: 14.r, color: Colors.black)
          : null,
    );
  }
}
