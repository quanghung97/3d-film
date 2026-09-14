import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';

/// Figma processing overlay shown after the backend accepts an Ask letter.
class AskProcessingOverlay extends StatelessWidget {
  const AskProcessingOverlay({required this.onBackToList, super.key});

  final VoidCallback onBackToList;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 11.w),
      child: SizedBox(
        key: AskPriestKey.processingOverlay,
        width: 368.w,
        child: Stack(
          children: [
            const Positioned.fill(child: AppDialogBg()),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 20.h, 12.w, 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Assets.images.askLetterSealedEnvelope.image(
                    width: 344.w,
                    height: 124.h,
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    l10n.askPriestProcessingTitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.title.medium.copyWith(
                      color: colors.text.onOverlay,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    l10n.askPriestProcessingDescription,
                    textAlign: TextAlign.center,
                    style: context.textTheme.body.text1.copyWith(
                      color: colors.text.onOverlay,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: l10n.askPriestBackToList,
                      onPressed: onBackToList,
                      size: AppButtonSize.l,
                      buttonKey: AskPriestKey.backToListButton,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
