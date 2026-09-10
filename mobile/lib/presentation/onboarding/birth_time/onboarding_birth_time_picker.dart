import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
import 'package:lifelight/presentation/onboarding/birth_time/widgets/onboarding_birth_time_picker_card.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// Composes the fifth onboarding step for an exact birth-time selection.
class OnboardingBirthTimePicker extends StatelessWidget {
  const OnboardingBirthTimePicker({
    required this.step,
    required this.totalSteps,
    required this.birthTime,
    required this.knowledge,
    required this.onTimeChanged,
    required this.onPeriodChanged,
    required this.onUnknownSelected,
    super.key,
  });

  final int step;
  final int totalSteps;
  final TimeOfDay birthTime;
  final BirthTimeKnowledge knowledge;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final ValueChanged<AppTimePickerPeriod> onPeriodChanged;
  final VoidCallback onUnknownSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingBirthTimePickerTitle,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: SizedBox(
                  width: double.infinity,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: OnboardingBirthTimePickerCard(
                      birthTime: birthTime,
                      knowledge: knowledge,
                      onTimeChanged: onTimeChanged,
                      onPeriodChanged: onPeriodChanged,
                      onUnknownSelected: onUnknownSelected,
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
