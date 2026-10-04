import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/shared/utils/date_time_formatters.dart';

/// G-05 — journal locked after too many wrong PIN attempts, with a live
/// countdown driven by [JournalGateBloc]'s local timer (never a re-fetch).
class JournalPinLockedView extends StatelessWidget {
  const JournalPinLockedView({
    required this.state,
    this.inTab = false,
    super.key,
  });

  final JournalGateLocked state;
  final bool inTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final textColors = context.appColors.text;
    final remaining = state.remaining;
    final countdown = remaining.toHHMMSS;

    return Stack(
      children: [
        Positioned.fill(
          child: Assets.images.pinSetupBackground.image(fit: BoxFit.cover),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                // Figma `325:3072`: the locked screen uses its own artwork
                // (`image 82`, 130x168) — a padlocked book, not the open
                // books of set-pin — starting 118dp below the top bar.
                118.verticalSpace,
                Assets.images.imageJournalLockedBook.image(
                  height: 168.h,
                  width: 130.w,
                ),
                16.verticalSpace,
                Text(
                  l10n.journalLockedTitle,
                  style: body.text1Intrinsic.copyWith(
                    color: textColors.base.white,
                  ),
                ),
                16.verticalSpace,
                Text(
                  l10n.journalLockedCountdownLabel,
                  textAlign: TextAlign.center,
                  style: body.text4Intrinsic.copyWith(
                    color: textColors.base.white,
                  ),
                ),
                8.verticalSpace,
                Text(
                  countdown,
                  key: NavJournalKey.lockedCountdown,
                  style: body.text1Intrinsic.bold.copyWith(
                    color: context.appColors.status.error,
                  ),
                ),
                16.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    buttonKey: NavJournalKey.lockedBackHome,
                    label: l10n.journalLockedBackHome,
                    onPressed: () => inTab
                        ? Navigator.of(context).pop(false)
                        : context.go(Routes.home),
                  ),
                ),
                16.verticalSpace,
                TextButton(
                  key: NavJournalKey.forgotPinButton,
                  onPressed: () => context.read<JournalGateBloc>().add(
                    const JournalGateEvent.forgotPinRequested(),
                  ),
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
                  style: body.text4Intrinsic.copyWith(
                    color: textColors.base.whiteSecondary,
                  ),
                ),
                40.verticalSpace,
              ],
            ),
          ),
        ),

        Positioned(
          top: MediaQuery.of(context).padding.top,
          left: 24.w,
          right: 0,
          child: AppBarWrapper(
            backButtonKey: NavJournalKey.pinBackButton,
            onBack: () =>
                inTab ? Navigator.of(context).pop(false) : context.pop(false),
            title: l10n.journalLockedAppBarTitle,
          ),
        ),
      ],
    );
  }
}
