import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// F-06/F-07 Free-tier sell block: below the real (backend-truncated) teaser
/// text, this shows a lead-in line, a blurred passage of deliberately
/// non-informational filler, and a button that hands off to the paywall.
///
/// The backend never sends Free devices the actual paid narrative (see
/// `backend/src/modules/synastry/helpers/synastry-teaser.helper.ts`), so
/// there is nothing hidden to reveal here. The blurred passage is fixed
/// height, fixed copy, and carries no API for injecting real reading
/// content — it only suggests that more writing exists below the teaser.
/// This widget is presentational: [onUpgrade] is the caller's hook to open
/// the paywall; this widget never navigates on its own.
class SynastryLockedRemainder extends StatelessWidget {
  const SynastryLockedRemainder({required this.onUpgrade, super.key});

  final VoidCallback onUpgrade;

  static const _blurSigma = 16.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = AppTypography.of(context);
    final colors = context.appColors;

    return Column(
      key: SynastryKey.lockedRemainder,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.synastryLockedLeadIn,
          key: SynastryKey.lockedLeadIn,
          style: typography.body.text4Intrinsic.copyWith(
            color: colors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        ClipRect(
          child: SizedBox(
            height: 120.r,
            width: double.infinity,
            child: ImageFiltered(
              key: SynastryKey.lockedMockPassage,
              imageFilter: ImageFilter.blur(
                sigmaX: _blurSigma,
                sigmaY: _blurSigma,
              ),
              child: Text(
                l10n.synastryLockedMockFiller,
                key: SynastryKey.lockedMockText,
                style: typography.body.text4Intrinsic.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.synastryLockedUnlockButton,
          onPressed: onUpgrade,
          buttonKey: SynastryKey.lockedUnlockButton,
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          l10n.synastryLockedProSupportingLine,
          key: SynastryKey.lockedSupportingLine,
          // `body.secondary` carries the dark on-surface colour meant for
          // light sheets; this block sits on the tab's dark ground.
          style: typography.body.text5Intrinsic128.copyWith(
            color: colors.text.base.whiteSecondary,
          ),
        ),
      ],
    );
  }
}
