import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/keys/app_button_key.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/presentation/onboarding/language/widgets/onboarding_language_title.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/language/widgets/onboarding_language_card.dart';
import 'package:astara/presentation/onboarding/shared/widgets/onboarding_step_header.dart';
import 'package:astara/common/widgets/button/app_glass_button.dart';

/// Language introduction from Figma node 3010:6953, before the eight steps.
class OnboardingLanguage extends StatefulWidget {
  const OnboardingLanguage({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<OnboardingLanguage> createState() => _OnboardingLanguageState();
}

class _OnboardingLanguageState extends State<OnboardingLanguage> {
  late AppLanguageChoice _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = AppLanguageChoice.fromCode(
      AppLanguageManager.defaultLanguageCode,
    )!;
  }

  void _continue() {
    if (_saving) return;
    setState(() => _saving = true);
    context.read<AppLanguageBloc>().add(
      AppLanguageEvent.languageChanged(_selected.code),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = lookupAppLocalizations(Locale(_selected.code));
    ScreenUtilPlus.of(context);
    return BlocListener<AppLanguageBloc, AppLanguageState>(
      listener: (context, state) {
        if (_saving &&
            state is AppLanguageReady &&
            state.languageCode == _selected.code) {
          widget.onComplete();
        }
      },
      child: SafeArea(
        key: OnboardingKey.languageScreen,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                key: OnboardingKey.languageScroll,
                child: Column(
                  children: [
                    //* Step Header Section: Displays the language introduction and progress.
                    OnboardingStepHeader(
                      step: 1,
                      totalSteps: 8,
                      title: l10n.onboardingChooseLanguage,
                      localizations: l10n,
                      titleWidget: OnboardingLanguageTitle(selected: _selected),
                    ),
                    //* Language Section: Selects one of the supported languages.
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
                      child: OnboardingLanguageCard(
                        selected: _selected,
                        onChanged: _saving
                            ? null
                            : (value) => setState(() => _selected = value),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            //* Continue Section: Persists the choice before entering onboarding.
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
              child: AppGlassButton(
                label: l10n.onboardingContinue,
                buttonKey: OnboardingKey.languageContinue,
                labelKey: AppButtonKey.label,
                onPressed: _saving ? null : _continue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
