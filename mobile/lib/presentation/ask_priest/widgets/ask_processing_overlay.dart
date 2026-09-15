import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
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
        height: 484.h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -15.5.w,
              top: 0,
              width: 398.4.w,
              height: 488.8.h,
              child: Assets.images.askPriestProcessingLetter.image(
                key: AskPriestKey.processingLetterArtwork,
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: 11.w,
              right: 11.w,
              bottom: 20.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.askPriestProcessingTitle,
                    key: AskPriestKey.processingTitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.title.medium.copyWith(
                      color: colors.text.onOverlay,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  SizedBox(
                    width: 324.w,
                    child: Text(
                      l10n.askPriestProcessingDescription,
                      key: AskPriestKey.processingDescription,
                      textAlign: TextAlign.center,
                      style: context.textTheme.body.text4Medium.copyWith(
                        color: colors.text.onOverlay,
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  SizedBox(
                    width: 346.w,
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
