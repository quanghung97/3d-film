import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
import 'package:lifelight/presentation/onboarding/birth_time/widgets/onboarding_birth_time_card.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

export 'onboarding_birth_time_options.dart';

/// Composes the fourth onboarding step for collecting birth-time certainty.
class OnboardingBirthTime extends StatelessWidget {
  const OnboardingBirthTime({
    required this.step,
    required this.totalSteps,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// One-based step number shown in the progress header.
  final int step;

  /// Total number of onboarding steps.
  final int totalSteps;

  /// Current birth-time knowledge selection.
  final BirthTimeKnowledge selected;

  /// Persists the selected birth-time knowledge in the owning BLoC.
  final ValueChanged<BirthTimeKnowledge> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingBirthTimeTitle,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.only(top: 16.h),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 16.h,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: OnboardingBirthTimeCard(
                      selected: selected,
                      onChanged: onChanged,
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
