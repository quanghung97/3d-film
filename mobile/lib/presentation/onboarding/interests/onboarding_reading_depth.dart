import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_length_card.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// Composes the reading-length choice that follows the reading-voice page.
class OnboardingReadingDepth extends StatelessWidget {
  const OnboardingReadingDepth({
    required this.step,
    required this.totalSteps,
    required this.selected,
    required this.isPro,
    required this.onBriefSelected,
    required this.onPaidOptionSelected,
    super.key,
  });

  final int step;
  final int totalSteps;
  final ReadingDepthEnum selected;
  final bool isPro;
  final ValueChanged<ReadingDepthEnum> onBriefSelected;
  final ValueChanged<ReadingDepthEnum> onPaidOptionSelected;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        //* Progress Header Section: Show the active onboarding step.
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingReadingLengthTitle,
        ),
        //* Reading Choices Section: Offer three reading depths.
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: OnboardingKey.readingLengthList,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 48.h, 16.w, 20.h),
                  child: Column(
                    children: [
                      for (final length in ReadingDepthEnum.values) ...[
                        if (length != ReadingDepthEnum.values.first)
                          SizedBox(height: 12.h),
                        OnboardingReadingDepthCard(
                          cardKey: OnboardingKey.readingLengthOption(
                            length.name,
                          ),
                          lockKey: OnboardingKey.readingLengthLock(length.name),
                          titleKey: OnboardingKey.readingLengthTitle(
                            length.name,
                          ),
                          descriptionKey:
                              OnboardingKey.readingLengthDescription(
                                length.name,
                              ),
                          selectionIndicatorKey:
                              OnboardingKey.readingLengthSelectionIndicator(
                                length.name,
                              ),
                          proLabelKey: OnboardingKey.readingLengthProLabel(
                            length.name,
                          ),
                          title: length.title(l10n),
                          description: length.description(l10n),
                          selected: length == selected,
                          pro: length != ReadingDepthEnum.brief,
                          locked: length != ReadingDepthEnum.brief && !isPro,
                          onTap: switch (length) {
                            ReadingDepthEnum.brief => () => onBriefSelected(
                              length,
                            ),
                            ReadingDepthEnum.balanced ||
                            ReadingDepthEnum.deep => () => onPaidOptionSelected(
                              length,
                            ),
                          },
                        ),
                      ],
                    ],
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
