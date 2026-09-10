import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/fonts.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_option_chip.dart';

/// Displays the selectable life-domain chips for the interests step.
class OnboardingInterestsCard extends StatelessWidget {
  const OnboardingInterestsCard({
    required this.selected,
    required this.onInterestToggled,
    super.key,
  });

  /// Interests currently rendered as selected.
  final List<OnboardingInterest> selected;

  /// Called when a chip is tapped.
  final ValueChanged<OnboardingInterest> onInterestToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return SizedBox(
      key: OnboardingKey.interestsCard,
      width: double.infinity,
      height: 343.h,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: 32.h, left: 24.w, right: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //* Interest Description Section: Explains the first cosmic reading focus.
                  Text(
                    l10n.onboardingInterestsDescription,
                    key: OnboardingKey.interestsDescription,
                    style: typography.body.compact.copyWith(
                      fontFamily: FontFamily.cormorantGaramond,
                      color: colors.text.secondary,
                      fontSize: 14.sp,
                      height: 16.954 / 14,
                    ),
                  ),
                  SizedBox(height: 16.36.h),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.border.secondary,
                  ),
                  SizedBox(height: 16.36.h),
                  //* Interest Prompt Section: Introduces the selectable life domains.
                  Text(
                    l10n.onboardingInterestsPrompt,
                    key: OnboardingKey.interestsPrompt,
                    style: typography.body.emphasis.copyWith(
                      color: colors.text.onPrimary,
                      fontSize: 16.sp,
                      height: 20.48 / 16,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  //* Interest Options Section: Allows multiple domains to be selected.
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      _interestOption(OnboardingInterest.health, 93, l10n),
                      _interestOption(OnboardingInterest.career, 99, l10n),
                      _interestOption(OnboardingInterest.finance, 94, l10n),
                      _interestOption(
                        OnboardingInterest.spirituality,
                        91,
                        l10n,
                      ),
                      _interestOption(
                        OnboardingInterest.lovePartnership,
                        147,
                        l10n,
                      ),
                      _interestOption(OnboardingInterest.family, 88, l10n),
                      _interestOption(
                        OnboardingInterest.fengShuiLifestyle,
                        174,
                        l10n,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _interestOption(
    OnboardingInterest value,
    double width,
    AppLocalizations l10n,
  ) => OnboardingProfileOptionChip(
    key: OnboardingKey.interestOption(value.name),
    label: value.displayName(l10n),
    width: width,
    selected: selected.contains(value),
    onTap: () => onInterestToggled(value),
  );
}
