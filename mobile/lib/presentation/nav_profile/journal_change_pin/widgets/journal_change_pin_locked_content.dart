import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/shared/utils/date_time_formatters.dart';

/// Change-PIN blocked by an active lockout (`AUTH-004`).
///
/// The same G-05 treatment the journal gate uses, rendered in place rather
/// than by routing away: the user came here from Settings, so sending them to
/// the journal's own locked screen would drop them in a different feature with
/// no way back to where they were.
class JournalChangePinLockedContent extends StatelessWidget {
  const JournalChangePinLockedContent({
    required this.remaining,
    required this.onForgotPin,
    required this.onBackHome,
    super.key,
  });

  /// Time left on the lockout, ticked by the bloc once a second.
  final Duration remaining;

  /// Hands off to the journal gate's re-auth flow, the only route out of a
  /// lockout before it expires.
  final VoidCallback onForgotPin;

  /// Leaves for Home. The back button is a small target in the corner, and
  /// there is nothing else to do on this screen until the countdown ends.
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final textColors = context.appColors.text;

    return Column(
      key: NavProfileKey.changePinLocked,
      children: [
        118.verticalSpace,
        Assets.images.imageJournalLockedBook.image(height: 168.h, width: 130.w),
        16.verticalSpace,
        Text(
          l10n.journalLockedTitle,
          style: body.text1Intrinsic.copyWith(color: textColors.base.white),
        ),
        16.verticalSpace,
        Text(
          l10n.journalLockedCountdownLabel,
          textAlign: TextAlign.center,
          style: body.text4Intrinsic.copyWith(color: textColors.base.white),
        ),
        8.verticalSpace,
        Text(
          remaining.toHHMMSS,
          key: NavProfileKey.changePinLockedCountdown,
          style: body.text1Intrinsic.copyWith(
            color: context.appColors.status.error,
          ),
        ),
        16.verticalSpace,
        SizedBox(
          width: double.infinity,
          child: AppButton(
            buttonKey: NavProfileKey.changePinLockedBackHome,
            label: l10n.journalLockedBackHome,
            onPressed: onBackHome,
          ),
        ),
        16.verticalSpace,
        // The only way out of a lockout that has hours left: re-authenticating
        // with the identity provider resets the PIN without the old one. The
        // gate's own locked screen offers the same escape, so omitting it here
        // would leave Settings a dead end until the countdown expires.
        TextButton(
          key: NavProfileKey.changePinLockedForgot,
          onPressed: onForgotPin,
          child: Text(
            l10n.journalForgotPin,
            style: body.text4.copyWith(
              color: textColors.base.white,
              decoration: TextDecoration.underline,
              decorationColor: textColors.base.white,
            ),
          ),
        ),
        16.verticalSpace,
        Text(
          l10n.journalLockedDescription,
          textAlign: TextAlign.center,
          style: body.text4Intrinsic.copyWith(color: textColors.base.white),
        ),
      ],
    );
  }
}
