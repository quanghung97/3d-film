import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// One page of the onboarding carousel: an illustration plus a title and
/// description.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    required this.illustration,
    required this.title,
    required this.description,
    super.key,
  });

  final Widget illustration;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        illustration,
        SizedBox(height: AppSpacing.xxl),
        Text(
          title,
          style: AppTypography.of(context).title.large,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.sm),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            description,
            style: AppTypography.of(context).body.secondary,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
