import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/birthdate/widgets/onboarding_birthdate_card.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// Composes the second onboarding step for collecting a user's birthdate.
class OnboardingBirthDate extends StatelessWidget {
  const OnboardingBirthDate({
    required this.step,
    required this.totalSteps,
    required this.birthDate,
    required this.onBirthDateChanged,
    super.key,
  });

  /// One-based step number shown in the progress header.
  final int step;

  /// Total number of onboarding steps.
  final int totalSteps;

  /// Date currently selected for this onboarding flow.
  final DateTime birthDate;

  /// Persists a changed date in the owning onboarding BLoC.
  final ValueChanged<DateTime> onBirthDateChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingBirthDateTitle,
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
                    child: Transform.translate(
                      offset: Offset(0, -20.h),
                      child: OnboardingBirthDateCard(
                        birthDate: birthDate,
                        onBirthDateChanged: onBirthDateChanged,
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
