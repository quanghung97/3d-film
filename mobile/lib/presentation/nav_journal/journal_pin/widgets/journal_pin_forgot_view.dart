import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Explains reset recovery before pushing the dedicated reauthentication screen.
class JournalPinForgotView extends StatelessWidget {
  const JournalPinForgotView({required this.state, this.inTab = false, super.key});

  final JournalGateReauth state;
  final bool inTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final textColors = context.appColors.text;

    return Stack(
      // fit.expand, not the default: a Stack sizes itself to its largest
      // non-positioned child, and the scroll view below shrinks to its
      // content. Without this the full-bleed background stops where the
      // content ends and the rest of the screen renders bare.
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Assets.images.pinSetupBackground.image(fit: BoxFit.cover),
        ),

        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            // Same reasoning as the PIN entry view: Figma's gaps budget for
            // its own text metrics, and this screen carries two paragraphs
            // and the sign-in button, so it scrolls rather than overflowing
            // under a longer translation or a larger text scale.
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Figma `331:9715`: the same padlocked-book artwork the
                  // locked screen uses (`image 82`, 130x168), 140dp below the
                  // top bar. Gaps between every block are a uniform 16dp.
                  140.verticalSpace,
                  Assets.images.imageJournalLockedBook.image(
                    height: 168.h,
                    width: 130.w,
                  ),
                  16.verticalSpace,
                  Text(
                    l10n.journalResetPinTitle,
                    style: body.text1Intrinsic.copyWith(
                      color: textColors.base.white,
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    l10n.journalResetPinDescription,
                    textAlign: TextAlign.center,
                    style: body.text4Intrinsic.copyWith(
                      color: textColors.base.white,
                    ),
                  ),
                  if (state.error != null) ...[
                    16.verticalSpace,
                    Text(
                      _errorMessage(l10n, state.error!),
                      key: NavJournalKey.reauthError,
                      textAlign: TextAlign.center,
                      style: body.text4Intrinsic.copyWith(
                        color: context.appColors.status.error,
                      ),
                    ),
                  ],
                  16.verticalSpace,
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      buttonKey: NavJournalKey.signInToResetButton,
                      label: l10n.journalSignInToReset,
                      onPressed: () => context.push<void>(
                        Routes.journalPinReauth,
                        extra: context.read<JournalGateBloc>(),
                      ),
                    ),
                  ),
                  // Figma places the privacy warning below the sign-in action
                  // (y=616, after the button at y=548), not above it.
                  16.verticalSpace,
                  Text(
                    l10n.journalResetPinWarning,
                    textAlign: TextAlign.center,
                    style: body.text5.copyWith(
                      color: context.appColors.text.base.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Positioned(
          top: MediaQuery.of(context).padding.top,
          left: 24.w,
          right: 0,
          child: AppBarWrapper(
            backButtonKey: NavJournalKey.pinBackButton,
            onBack: () => inTab
                ? Navigator.of(context).pop(false)
                : context.pop(false),
            title: '',
          ),
        ),
      ],
    );
  }

  String _errorMessage(AppLocalizations l10n, ApiException error) {
    if (error.message == 'account_mismatch' ||
        error.meta['reason'] == 'account_mismatch') {
      return l10n.journalReauthAccountMismatchError;
    }
    // The re-auth proof expired (or was never stamped) — matched on the wire
    // contract rather than a sentinel message, since this one is a real
    // backend 403. `displayError` would fall back to the generic AUTH-003
    // copy, which reads as an onboarding/entitlement problem.
    if (error.code == AppErrorCodeConstants.accessRestricted &&
        error.meta['reason'] == 'reauth_required') {
      return l10n.journalReauthExpiredError;
    }
    return error.displayError(l10n);
  }
}
