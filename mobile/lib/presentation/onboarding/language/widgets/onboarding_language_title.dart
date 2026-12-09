import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Reserves the largest translated title footprint at the current text scale.
class OnboardingLanguageTitle extends StatelessWidget {
  const OnboardingLanguageTitle({required this.selected, super.key});

  final AppLanguageChoice selected;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.centerLeft,
    children: [
      for (final language in AppLanguageChoice.values)
        Visibility(
          visible: language == selected,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Text(
            lookupAppLocalizations(
              Locale(language.code),
            ).onboardingChooseLanguage,
            key: language == selected ? OnboardingKey.languageTitle : null,
            textAlign: TextAlign.start,
            style: context.textTheme.body.text2Intrinsic.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
        ),
    ],
  );
}
