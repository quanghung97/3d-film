import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/app_pin_header/app_pin_header.dart';
import 'package:lifelight/common/widgets/app_pin_indicator/app_pin_indicator.dart';
import 'package:lifelight/common/widgets/app_pin_keyboard/app_pin_keyboard.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/widgets/journal_change_pin_locked_content.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/widgets/journal_change_pin_updated_content.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

/// Change journal PIN (UC-JOUR-W-03, S-07-01 §4a) — Figma `601:9553`
/// (current PIN) → `601:9480` (new PIN) → `860:9221` (confirm) →
/// `601:9760` (success dialog).
///
/// A full-screen route rather than a sheet: Figma draws all three steps as
/// the same chrome-free PIN screen the gate uses, and the keypad needs the
/// whole height. The three PINs are collected **one after another on this one
/// screen** — the numeric keypad fills a single field at a time, so three
/// simultaneous boxes would leave two of them inert.
class JournalChangePinScreen extends StatelessWidget {
  const JournalChangePinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JournalChangePinBloc, JournalChangePinState>(
      listenWhen: (previous, current) =>
          previous.submitting != current.submitting ||
          previous.isSuccess != current.isSuccess ||
          previous.needsSetup != current.needsSetup,
      listener: (context, state) {
        if (state.needsSetup) {
          context.pushReplacement(Routes.journalPin);
          return;
        }
        if (state.submitting) {
          AppLoading.show();
        } else {
          AppLoading.dismiss(context);
        }

        if (state.isSuccess) _showUpdatedDialog(context);
      },
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        final bloc = context.read<JournalChangePinBloc>();
        final numberKeys = {
          for (var digit = 0; digit <= 9; digit++)
            digit: NavProfileKey.changePinDigit(digit),
        };

        return Scaffold(
          key: NavProfileKey.changePinScreen,
          body: Stack(
            children: [
              Positioned.fill(
                child: Assets.images.pinSetupBackground.image(
                  fit: BoxFit.cover,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                height: double.infinity,
                width: double.infinity,
                child: SafeArea(
                  // Figma stacks these at fixed gaps. Real text is a few
                  // pixels taller than its text metrics budget for, and a
                  // longer localization or larger text scale adds more, so the
                  // column scrolls rather than overflowing.
                  child: state.probing
                      // The probe decides between a keypad and a countdown.
                      // Rendering the keypad first and swapping it out reads
                      // as the screen changing its mind.
                      ? const Center(child: AppCircularProgress(size: 28))
                      : state.statusFailed
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.apiErrorGeneric,
                                key: NavProfileKey.changePinStatusError,
                                textAlign: TextAlign.center,
                                style: context.textTheme.body.text4.copyWith(
                                  color: context.appColors.text.base.white,
                                ),
                              ),
                              TextButton(
                                key: NavProfileKey.changePinStatusRetry,
                                onPressed: () => bloc.add(
                                  const JournalChangePinEvent.started(),
                                ),
                                child: Text(l10n.journalRetryCta),
                              ),
                            ],
                          ),
                        )
                      : state.needsSetup
                      ? const Center(child: AppCircularProgress(size: 28))
                      : state.isLocked
                      // A running lockout refuses `changePin` outright, so the
                      // keypad is replaced rather than merely disabled: every
                      // guess would be rejected by the backend, and a live
                      // keypad invites the user to waste them.
                      ? JournalChangePinLockedContent(
                          remaining: state.lockRemaining ?? Duration.zero,
                          // Replaced rather than stacked: backing out of
                          // re-auth must not return to a change-PIN screen the
                          // lockout still refuses.
                          // `extra: true` opens the gate straight on "Reset
                          // Your PIN". Without it the route probes, derives
                          // the same AUTH-004, and shows this very countdown
                          // again — the lockout is what the user is escaping.
                          onForgotPin: () => context.pushReplacement(
                            Routes.journalPin,
                            extra: true,
                          ),
                          onBackHome: () => context.go(Routes.home),
                        )
                      : Column(
                          children: [
                            AppPinHeader(
                              title: _stepTitle(l10n, state.step),
                              titleKey: NavProfileKey.changePinTitle,
                              description: _stepDescription(l10n, state.step),
                              descriptionKey:
                                  NavProfileKey.changePinDescription,
                            ),
                            8.verticalSpace,
                            AppPinIndicator(
                              key: NavProfileKey.changePinIndicator,
                              value: state.pin,
                              hasError: state.error != null,
                            ),

                            8.verticalSpace,
                            Text(
                              _errorMessage(l10n, state),
                              key: NavProfileKey.changePinError,
                              textAlign: TextAlign.center,
                              style: context
                                  .textTheme
                                  .body
                                  .text4Intrinsic
                                  .semibold
                                  .copyWith(
                                    color: context.appColors.status.error,
                                  )
                                  .fontNormal,
                            ),
                            // Figma `601:9553`: pin-dots end at y=421 and row-0
                            // starts at y=497. The 76dp gap is the design's 48dp
                            // plus the 28dp of padding its `keypad` frame carries
                            // above row-0 — padding AppPinKeyboard does not
                            // reproduce, since it renders the rows alone.
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  AppPinKeyboard(
                                    key: NavProfileKey.changePinKeypad,
                                    enabled: !state.submitting,
                                    fill: AppPinKeyboardFill.elevated,
                                    numberKeys: numberKeys,
                                    deleteKey: NavProfileKey.changePinDelete,
                                    onNumberPressed: (digit) => bloc.add(
                                      JournalChangePinEvent.digitEntered(digit),
                                    ),
                                    onDeletePressed: () => bloc.add(
                                      const JournalChangePinEvent.deletePressed(),
                                    ),
                                  ),
                                  32.verticalSpace,
                                  Text(
                                    l10n.journalPinRequiredHint,
                                    key: NavProfileKey.changePinHint,
                                    textAlign: TextAlign.center,
                                    style: context.textTheme.body.text4
                                        .copyWith(
                                          color:
                                              context.appColors.text.base.white,
                                        )
                                        .fontNormal,
                                  ),
                                ],
                              ),
                            ),

                            // Row-3 ends at y=749 and the hint starts at y=788:
                            // 39dp, of which 27dp is the keypad frame's bottom
                            // padding.
                          ],
                        ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 16.h,
                left: 24.w,
                child: AppBackButton(
                  key: NavProfileKey.changePinBackButton,
                  onPressed: () => context.pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Figma `601:9760` — an ornamental dialog over Profile. Dismissing it
  /// leaves the flow: the PIN has been rewritten, so returning to a spent
  /// keypad would be a dead end.
  void _showUpdatedDialog(BuildContext context) {
    AppDialogWrapper.showOrnamentalDialog<void>(
      context: context,
      content: (dialogCtx) => JournalChangePinUpdatedContent(
        key: NavProfileKey.changePinSuccessModal,
        onDone: () => Navigator.of(dialogCtx).pop(),
      ),
    ).then((_) {
      if (context.mounted) context.pop();
    });
  }

  String _stepTitle(AppLocalizations l10n, JournalChangePinStep step) =>
      switch (step) {
        JournalChangePinStep.current => l10n.journalChangePinCurrentStep,
        // Steps 2 and 3 are the set-PIN and confirm-PIN screens verbatim
        // (Figma `601:9480` / `860:9221` carry the same copy as G-01/G-02).
        JournalChangePinStep.newPin => l10n.journalPinSetupTitle,
        JournalChangePinStep.confirm => l10n.journalPinConfirmTitle,
      };

  String _stepDescription(AppLocalizations l10n, JournalChangePinStep step) =>
      switch (step) {
        JournalChangePinStep.current => l10n.journalChangePinCurrentDescription,
        JournalChangePinStep.newPin => l10n.journalPinSetupDescription,
        JournalChangePinStep.confirm => l10n.journalPinConfirmDescription,
      };

  String _errorMessage(AppLocalizations l10n, JournalChangePinState state) =>
      switch (state.error) {
        JournalChangePinError.mismatch => l10n.journalChangePinMismatchError,
        JournalChangePinError.wrongCurrentPin =>
          l10n.journalChangePinWrongCurrentError,
        // The screen hands off on a lockout, so this is only ever a brief
        // frame.
        JournalChangePinError.locked => l10n.apiErrorGeneric,
        JournalChangePinError.unknown || null => '',
      };
}
