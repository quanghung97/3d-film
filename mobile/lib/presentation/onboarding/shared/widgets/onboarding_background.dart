import 'package:flutter/material.dart';

/// The unbound dark-to-warm canvas shared by the onboarding form frames.
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.7962, 1],
        colors: [Color(0xFF0F0F0F), Color(0xFF30281D)],
      ),
    ),
  );
}
