import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_option_chip.dart';

/// Displays the selectable life-domain chips for the interests step.
class OnboardingInterestsCard extends StatelessWidget {
  const OnboardingInterestsCard({
    required this.selected,
    required this.onInterestToggled,
    super.key,
  });

  /// Interests currently rendered as selected.
  final List<InterpretationDomain> selected;

  /// Called when a chip is tapped.
  final ValueChanged<InterpretationDomain> onInterestToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Container(
      key: OnboardingKey.interestsCard,
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 343.h),
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
          Padding(
            padding: EdgeInsets.only(
              top: 32.h,
              bottom: 32.h,
              left: 24.w,
              right: 24.w,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //* Interest Description Section: Explains the first cosmic reading focus.
                Text(
                  l10n.onboardingInterestsDescription,
                  key: OnboardingKey.interestsDescription,
                  style: typography.body.text4OnboardingIntro.copyWith(
                    color: colors.text.secondary,
                  ),
                ),
                SizedBox(height: 16.36.h),
                Divider(
                  key: OnboardingKey.interestsDivider,
                  height: 1,
                  thickness: 1,
                  color: colors.border.secondary,
                ),
                SizedBox(height: 16.36.h),
                //* Interest Prompt Section: Introduces the selectable life domains.
                Text(
                  l10n.onboardingInterestsPrompt,
                  key: OnboardingKey.interestsPrompt,
                  style: typography.body.text3Intrinsic.semibold.copyWith(
                    color: colors.text.onPrimary,
                  ),
                ),
                SizedBox(height: 12.h),
                //* Interest Options Section: Allows multiple domains to be selected.
                Wrap(
                  key: OnboardingKey.interestsCatalog,
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    _interestOption(InterpretationDomain.health, 93, l10n),
                    _interestOption(InterpretationDomain.career, 99, l10n),
                    _interestOption(InterpretationDomain.finance, 94, l10n),
                    _interestOption(InterpretationDomain.spiritual, 91, l10n),
                    _interestOption(InterpretationDomain.love, 147, l10n),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _interestOption(
    InterpretationDomain value,
    double width,
    AppLocalizations l10n,
  ) => OnboardingProfileOptionChip(
    key: OnboardingKey.interestOption(value.name),
    label: value.displayName(l10n),
    labelKey: OnboardingKey.interestLabel(value.name),
    width: width,
    wrapLabel: true,
    selected: selected.contains(value),
    onTap: () => onInterestToggled(value),
  );
}
