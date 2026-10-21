import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

class OnboardingLocationSettingsContent extends StatelessWidget {
  const OnboardingLocationSettingsContent({required this.onChoice, super.key});

  final ValueChanged<bool> onChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = context.appColors.text.base.white;
    return LayoutBuilder(
      builder: (context, constraints) {
        final artworkScale = constraints.maxWidth / 712;
        return Column(
          key: OnboardingKey.locationSettingsDialog,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 252 * artworkScale,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  104 * artworkScale,
                  AppSpacing.xxl,
                  AppSpacing.md,
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: constraints.maxWidth - AppSpacing.xxl * 2,
                      child: Text(
                        l10n.locationPermissionSettingsTitle,
                        key: OnboardingKey.locationSettingsTitle,
                        textAlign: TextAlign.center,
                        style: context.textTheme.body.text2.semibold.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  20.r,
                  AppSpacing.xxl,
                  60.r,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.locationPermissionSettingsDescription,
                        key: OnboardingKey.locationSettingsDescription,
                        textAlign: TextAlign.center,
                        style: context.textTheme.body.text4Intrinsic.copyWith(
                          color: color,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xl),
                      AppButton(
                        buttonKey: OnboardingKey.locationSettingsOpen,
                        label: l10n.locationPermissionSettingsOpenAction,
                        wrapLabel: true,
                        onPressed: () => onChoice(true),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      AppButton(
                        buttonKey: OnboardingKey.locationSettingsDismiss,
                        label: l10n.locationPermissionSettingsDismiss,
                        wrapLabel: true,
                        variant: AppButtonVariant.link,
                        onPressed: () => onChoice(false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
