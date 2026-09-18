import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_length_options.dart';
import 'package:lifelight/presentation/onboarding/interests/widgets/onboarding_reading_length_card.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// Composes the reading-length choice that follows the reading-voice page.
class OnboardingReadingLength extends StatelessWidget {
  const OnboardingReadingLength({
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
  final ReadingLengthEnum selected;
  final bool isPro;
  final ValueChanged<ReadingLengthEnum> onBriefSelected;
  final ValueChanged<ReadingLengthEnum> onPaidOptionSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingReadingLengthTitle,
        ),
        Expanded(
          child: ListView.separated(
            key: OnboardingKey.readingLengthList,
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
            itemCount: ReadingLengthEnum.values.length,
            separatorBuilder: (_, _) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              final length = ReadingLengthEnum.values[index];
              return OnboardingReadingLengthCard(
                cardKey: OnboardingKey.readingLengthOption(length.name),
                lockKey: OnboardingKey.readingLengthLock(length.name),
                title: length.title(l10n),
                description: length.description(l10n),
                selected: length == selected,
                pro: length != ReadingLengthEnum.brief,
                locked: length != ReadingLengthEnum.brief && !isPro,
                onTap: switch (length) {
                  ReadingLengthEnum.brief => () => onBriefSelected(
                    length,
                  ),
                  ReadingLengthEnum.balanced ||
                  ReadingLengthEnum.deep =>
                    () => onPaidOptionSelected(length),
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
