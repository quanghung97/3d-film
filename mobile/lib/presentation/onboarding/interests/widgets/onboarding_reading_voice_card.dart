import 'package:flutter/material.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_choice.dart';

/// A single selectable interpretation voice styled by the Figma card variants.
class OnboardingReadingVoiceCard extends StatelessWidget {
  const OnboardingReadingVoiceCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    this.pro = false,
    this.locked = false,
    this.lockKey,
    this.titleKey,
    this.descriptionKey,
    this.selectionIndicatorKey,
    super.key,
  });

  final bool pro;
  final bool locked;
  final Key? lockKey;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  final Key? titleKey;
  final Key? descriptionKey;
  final Key? selectionIndicatorKey;

  @override
  Widget build(BuildContext context) => OnboardingReadingChoice(
    title: title,
    description: description,
    selected: selected,
    pro: pro,
    locked: locked,
    onTap: onTap,
    lockKey: lockKey,
    titleKey: titleKey,
    descriptionKey: descriptionKey,
    selectionIndicatorKey: selectionIndicatorKey,
  );
}
