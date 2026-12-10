import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_voice_options.dart'
    as reading_voice;
import 'package:astara/presentation/onboarding/shared/widgets/onboarding_reading_choice.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_header.dart';

/// The technical seventh onboarding page, labeled as step six in the UI.
class OnboardingReadingVoiceStep extends StatelessWidget {
  const OnboardingReadingVoiceStep({
    required this.step,
    required this.totalSteps,
    required this.selected,
    required this.onChanged,
    this.isPro = false,
    super.key,
  });

  final bool isPro;
  final int step;
  final int totalSteps;
  final reading_voice.ReadingVoiceEnum selected;
  final ValueChanged<reading_voice.ReadingVoiceEnum> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final voices = [
      reading_voice.ReadingVoiceEnum.beginnerFriendly,
      ...reading_voice.ReadingVoiceEnum.values.where(
        (voice) => voice != reading_voice.ReadingVoiceEnum.beginnerFriendly,
      ),
    ];

    return Column(
      children: [
        //* Reading Voice Header Section: Identifies the nested choice in step six.
        OnboardingProfileHeader(
          step: step,
          totalSteps: totalSteps,
          title: l10n.onboardingReadingVoiceTitle,
        ),
        Expanded(
          child: ListView.separated(
            key: OnboardingKey.readingVoiceScrollView,
            padding: EdgeInsets.fromLTRB(16.w, 48.h, 16.w, 20.h),
            itemCount: voices.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final voice = voices[index];
              return OnboardingReadingChoice(
                semanticsLabel: voice.title(l10n),
                cardKey: OnboardingKey.readingVoiceOption(voice.name),
                titleKey: OnboardingKey.readingVoiceTitle(voice.name),
                descriptionKey: OnboardingKey.readingVoiceDescription(
                  voice.name,
                ),
                selectionIndicatorKey:
                    OnboardingKey.readingVoiceSelectionIndicator(voice.name),
                title: voice.title(l10n),
                description: voice.description(l10n),
                selected: voice == selected,
                pro: voice != reading_voice.ReadingVoiceEnum.beginnerFriendly,
                locked:
                    voice != reading_voice.ReadingVoiceEnum.beginnerFriendly &&
                    !isPro,
                lockKey: OnboardingKey.readingVoiceLock(voice.name),
                onTap: () => onChanged(voice),
              );
            },
          ),
        ),
      ],
    );
  }
}
