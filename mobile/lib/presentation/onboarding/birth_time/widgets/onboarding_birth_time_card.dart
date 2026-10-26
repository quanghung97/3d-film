import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
import 'package:lifelight/presentation/onboarding/birth_time/widgets/onboarding_unknown_time_dialog.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

/// Renders the birth-time choices using the active and inactive dialog frames.
class OnboardingBirthTimeCard extends StatelessWidget {
  const OnboardingBirthTimeCard({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// Current birth-time knowledge selection.
  final BirthTimeKnowledge selected;

  /// Called after the user selects one of the birth-time choices.
  final ValueChanged<BirthTimeKnowledge> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      key: OnboardingKey.birthTimeCard,
      width: double.infinity,
      height: 563.h,
      child: Padding(
        padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 24.h),
        child: Column(
          children: [
            SizedBox(height: 116.h),
            _BirthTimeOption(
              optionKey: OnboardingKey.birthTimeYesOption,
              backgroundKey: OnboardingKey.birthTimeYesBackground,
              titleKey: OnboardingKey.birthTimeYesTitle,
              descriptionKey: OnboardingKey.birthTimeYesDescription,
              title: l10n.onboardingBirthTimeKnownTitle,
              description: l10n.onboardingBirthTimeKnownDescription,
              selected: selected == BirthTimeKnowledge.known,
              onTap: () => onChanged(BirthTimeKnowledge.known),
            ),
            SizedBox(height: 16.h),
            _BirthTimeOption(
              optionKey: OnboardingKey.birthTimeNoOption,
              backgroundKey: OnboardingKey.birthTimeNoBackground,
              titleKey: OnboardingKey.birthTimeUnknownTitle,
              descriptionKey: OnboardingKey.birthTimeUnknownDescription,
              title: l10n.onboardingBirthTimeUnknownTitle,
              description: l10n.onboardingBirthTimeUnknownDescription,
              selected: selected == BirthTimeKnowledge.unknown,
              onTap: () async {
                if (await OnboardingUnknownTimeDialog.confirm(context) &&
                    context.mounted) {
                  onChanged(BirthTimeKnowledge.unknown);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BirthTimeOption extends StatelessWidget {
  const _BirthTimeOption({
    required this.optionKey,
    required this.backgroundKey,
    required this.titleKey,
    required this.descriptionKey,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final Key optionKey;
  final Key backgroundKey;
  final Key titleKey;
  final Key descriptionKey;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: title,
      onTap: onTap,
      child: SizedBox(
        key: optionKey,
        width: double.infinity,
        height: 116.h,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 3.h),
                child: AppCardBg(isActive: selected, frameKey: backgroundKey),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    child: LayoutBuilder(
                      builder: (context, constraints) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                title,
                                key: titleKey,
                                style: typography.body.emphasis.copyWith(
                                  color: selected
                                      ? const Color(0xFF2D3243)
                                      : Colors.white.withValues(alpha: 0.8),
                                  fontSize: 16.sp,
                                  height: 20.48 / 16,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                description,
                                key: descriptionKey,
                                maxLines: 3,
                                overflow: TextOverflow.clip,
                                style: typography.body.regular.copyWith(
                                  color: selected
                                      ? const Color(0xFF6B675E)
                                      : Colors.white.withValues(alpha: 0.8),
                                  fontSize: 14.sp,
                                  height: 17.92 / 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
