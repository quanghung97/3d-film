import 'package:flutter/material.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_choice.dart';

/// Feature-local reading-length card matching the active/deactive Figma frame.
class OnboardingReadingDepthCard extends StatelessWidget {
  const OnboardingReadingDepthCard({
    required this.cardKey,
    required this.lockKey,
    required this.title,
    required this.description,
    required this.selected,
    required this.pro,
    required this.locked,
    required this.onTap,
    this.titleKey,
    this.descriptionKey,
    this.selectionIndicatorKey,
    super.key,
  });

  final Key cardKey;
  final Key lockKey;
  final Key? titleKey;
  final Key? descriptionKey;
  final Key? selectionIndicatorKey;
  final String title;
  final String description;
  final bool selected;
  final bool pro;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OnboardingReadingChoice(
    actionKey: cardKey,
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
