import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// G-03 — "Your Journal Is Protected" success content, presented inside
/// `AppDialogWrapper.showOrnamentalDialog` (reused as-is — no new modal
/// widget needed for this PR; `AppOrnateModal` with its 3 CTA layouts ships
/// with PR6).
class JournalPinSuccessContent extends StatelessWidget {
  const JournalPinSuccessContent({
    required this.onViewJournal,
    this.isReset = false,
    this.fromSettings = false,
    super.key,
  });

  final bool isReset;
  final bool fromSettings;

  final VoidCallback onViewJournal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final textColors = context.appColors.text;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Assets.images.bookPin.image(height: 100.h, width: 112.w),
          24.verticalSpace,
          Text(
            isReset
                ? l10n.journalResetSuccessTitle
                : l10n.journalProtectedTitle,
            textAlign: TextAlign.center,
            style: body.text1Intrinsic.semibold.copyWith(
              color: textColors.base.white,
            ),
          ),
          12.verticalSpace,
          Text(
            isReset
                ? (fromSettings
                      ? l10n.journalResetSuccessSettingsDescription
                      : l10n.journalResetSuccessDescription)
                : l10n.journalProtectedDescription,
            textAlign: TextAlign.center,
            style: body.text4Intrinsic.copyWith(color: textColors.base.white),
          ),
          24.verticalSpace,
          SizedBox(
            width: double.infinity,
            child: AppButton(
              buttonKey: NavJournalKey.successCta,
              label: fromSettings
                  ? l10n.journalBackToSettings
                  : l10n.journalProtectedCta,
              onPressed: onViewJournal,
            ),
          ),
        ],
      ),
    );
  }
}
