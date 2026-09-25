import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

/// "Journal Password Updated" confirmation, presented inside
/// `AppDialogWrapper.showOrnamentalDialog` (Figma `601:9760`).
///
/// Distinct from the gate's `JournalPinSuccessContent`: that one confirms a
/// *first* PIN and offers "View Journal", while this confirms a replacement
/// and returns to Profile — different copy, different destination.
class JournalChangePinUpdatedContent extends StatelessWidget {
  const JournalChangePinUpdatedContent({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final textColors = context.appColors.text;

    return Container(
      height: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          56.verticalSpace,
          Text(
            l10n.journalChangePinUpdatedTitle,
            textAlign: TextAlign.center,
            style: body.text1Intrinsic.semibold.copyWith(
              color: textColors.base.white,
            ),
          ),
          12.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Text(
              l10n.journalChangePinUpdatedDescription,
              textAlign: TextAlign.center,
              style: body.text4Intrinsic.copyWith(color: textColors.base.white),
            ),
          ),
          24.verticalSpace,
          SizedBox(
            width: double.infinity,
            child: AppButton(
              buttonKey: NavProfileKey.changePinSuccessCta,
              label: l10n.journalChangePinUpdatedCta,
              onPressed: onDone,
            ),
          ),
        ],
      ),
    );
  }
}
