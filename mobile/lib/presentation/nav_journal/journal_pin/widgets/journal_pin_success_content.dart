import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// G-03 — "Your Journal Is Protected" success content, presented inside
/// `AppDialogWrapper.showOrnamentalDialog` (reused as-is — no new modal
/// widget needed for this PR; `AppOrnateModal` with its 3 CTA layouts ships
/// with PR6).
class JournalPinSuccessContent extends StatelessWidget {
  const JournalPinSuccessContent({required this.onViewJournal, super.key});

  final VoidCallback onViewJournal;

  @override
  Widget build(BuildContext context) {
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
            l10n.journalProtectedTitle,
            textAlign: TextAlign.center,
            style: body.text1Intrinsic.semibold.copyWith(
              color: textColors.base.white,
            ),
          ),
          12.verticalSpace,
          Text(
            l10n.journalProtectedDescription,
            textAlign: TextAlign.center,
            style: body.text4Intrinsic.copyWith(color: textColors.base.white),
          ),
          24.verticalSpace,
          SizedBox(
            width: double.infinity,
            child: AppButton(
              buttonKey: NavJournalKey.successCta,
              label: l10n.journalProtectedCta,
              onPressed: onViewJournal,
            ),
          ),
        ],
      ),
    );
  }
}
