import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:lifelight/presentation/onboarding/interests/widgets/onboarding_interests_card.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// Composes the sixth onboarding step for selecting life interests.
class OnboardingInterests extends StatelessWidget {
  const OnboardingInterests({
    required this.step,
    required this.totalSteps,
    required this.selected,
    required this.onInterestToggled,
    super.key,
  });

  /// One-based step number shown in the progress header.
  final int step;

  /// Total number of onboarding steps.
  final int totalSteps;

  /// Interests currently selected in the onboarding flow.
  final List<InterpretationDomain> selected;

  /// Persists a toggled interest in the owning onboarding BLoC.
  final ValueChanged<InterpretationDomain> onInterestToggled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        //* Astrology Alignment Header Section: Shows step six progress.
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingInterestsTitle,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: SizedBox(
                  width: double.infinity,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: 91.h),
                      child: OnboardingInterestsCard(
                        selected: selected,
                        onInterestToggled: onInterestToggled,
                      ),
                    ),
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
