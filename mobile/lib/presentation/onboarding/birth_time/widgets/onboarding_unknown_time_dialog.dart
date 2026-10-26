import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

class OnboardingUnknownTimeDialog extends StatelessWidget {
  const OnboardingUnknownTimeDialog({super.key});

  static Future<bool> confirm(BuildContext context) async =>
      await AppDialogWrapper.showOrnamentalDialog<bool>(
        context: context,
        content: (_) => const OnboardingUnknownTimeDialog(),
      ) ==
      true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = context.appColors.text.base.white;
    ScreenUtilPlus.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Artwork-relative title region ends above the ornamental separator.
        final artworkScale = constraints.maxWidth / 712;
        return Column(
          key: OnboardingKey.unknownTimeDialog,
          children: [
            SizedBox(
              height: 252 * artworkScale,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  32.w,
                  104 * artworkScale,
                  32.w,
                  12.h,
                ),
                child: Center(
                  child: Text(
                    l10n.onboardingUnknownTimeWarningTitle,
                    key: OnboardingKey.unknownTimeDialogTitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.body.text2.semibold.copyWith(
                      color: color,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: OnboardingKey.unknownTimeBody,
                padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 32.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.onboardingUnknownTimeWarningDescription,
                      key: OnboardingKey.unknownTimeDialogDescription,
                      textAlign: TextAlign.center,
                      style: context.textTheme.body.text4Intrinsic.copyWith(
                        color: color,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    AppButton(
                      buttonKey: OnboardingKey.unknownTimeAgree,
                      label: l10n.onboardingUnknownTimeAgree,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    SizedBox(height: 4.h),
                    AppButton(
                      buttonKey: OnboardingKey.unknownTimeCancel,
                      label: l10n.commonCancel,
                      variant: AppButtonVariant.link,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
