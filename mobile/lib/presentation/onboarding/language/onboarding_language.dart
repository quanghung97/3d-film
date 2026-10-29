import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/button/app_button.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/language/widgets/onboarding_language_card.dart';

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
    final l10n = AppLocalizations.of(context)!;
    ScreenUtilPlus.of(context);
    return BlocListener<AppLanguageBloc, AppLanguageState>(
      listener: (context, state) {
        if (_saving &&
            state is AppLanguageReady &&
            state.languageCode == _selected.code) {
          widget.onComplete();
        }
      },
      child: Stack(
        key: OnboardingKey.languageScreen,
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Assets.images.onboardingLocationBackground.image(
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    key: OnboardingKey.languageScroll,
                    padding: EdgeInsets.fromLTRB(
                      16.w,
                      144.h,
                      16.w,
                      24.h,
                    ),
                    child: Column(
                      children: [
                        //* Title Section: Introduces the supported language choice.
                        Text(
                          l10n.onboardingChooseLanguage,
                          key: OnboardingKey.languageTitle,
                          textAlign: TextAlign.center,
                          style: context.textTheme.body.text1Intrinsic.copyWith(
                            color: context.appColors.text.base.white,
                          ),
                        ),
                        SizedBox(height: 24.h),
                        //* Language Card Section: Selects one of the seven account languages.
                        OnboardingLanguageCard(
                          selected: _selected,
                          onChanged: _saving
                              ? null
                              : (value) => setState(() => _selected = value),
                        ),
                      ],
                    ),
                  ),
                ),
                //* Continue Section: Persists the local choice before entering onboarding.
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 14.h),
                  child: AppButton(
                    label: l10n.onboardingContinue,
                    buttonKey: OnboardingKey.languageContinue,
                    size: AppButtonSize.l,
                    enabled: !_saving,
                    onPressed: _saving ? null : _continue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
