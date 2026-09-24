import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/app_pin_keyboard/app_pin_keyboard.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/journal_pin_entry_view.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/widgets/journal_pin_forgot_view.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/widgets/journal_pin_locked_view.dart';
import 'package:lifelight/presentation/nav_journal/journal_pin/widgets/journal_pin_success_content.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Full-screen route (`Routes.journalPin`) hosting G-01..G-06, gated by
/// [JournalGateBloc]. Q-8: PIN screens have no bottom-nav in Figma, so they
/// are a pushed route rather than in-tab content.
///
/// The [JournalGateBloc] is provided by the router (see `app_router.dart`),
/// matching the rest of the app's screens — this widget only reads it, so
/// it can be tested with `BlocProvider.value` and a fake bloc.
class JournalPinScreen extends StatelessWidget {
  const JournalPinScreen({
    this.fromSettings = false,
    this.inTab = false,
    super.key,
  });

  final bool fromSettings;
  final bool inTab;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JournalGateBloc, JournalGateState>(
      listener: (context, state) {
        if (state is JournalGateReauth) {
          if (!inTab) AppLoading.dismiss(context);
          return;
        }
        if (!inTab) {
          if (state.isSubmitting) {
            AppLoading.show();
          } else {
            AppLoading.dismiss(context);
          }
        }
        if (!state.isSubmitting && state.hasError) {
          AppToast.show(
            message: state.error == null
                ? l10n.somethingWentWrong
                : _errorMessage(state.error!),
            type: AppToastType.error,
          );
        }

        if (state is JournalGateSuccess) {
          AppDialogWrapper.showOrnamentalDialog<void>(
            context: context,
            content: (dialogCtx) => JournalPinSuccessContent(
              key: NavJournalKey.successModal,
              isReset: state.isReset,
              fromSettings: fromSettings,
              onViewJournal: () {
                Navigator.of(dialogCtx).pop();
              },
            ),
          ).then((_) {
            if (context.mounted) {
              context.read<JournalGateBloc>().add(
                const JournalGateEvent.successAcknowledged(),
              );
            }
          });
        }
        if (state is JournalGateUnlocked && Navigator.of(context).canPop()) {
          if (inTab) {
            Navigator.of(context).pop(true);
          } else {
            context.pop();
          }
        }
      },
      builder: (context, state) {
        return Scaffold(
          key: NavJournalKey.pinScreen,
          body: Stack(
            children: [
              Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: context.appThemeAssets.backgroundImage.image().image,
                    fit: BoxFit.cover,
                  ),
                ),
                child: switch (state) {
                  JournalGateLocked() => JournalPinLockedView(state: state, inTab: inTab),
                  JournalGateReauth() => JournalPinForgotView(state: state, inTab: inTab),
                  JournalGateNeedSetPin() => JournalPinEntryView(
                    inTab: inTab,
                    title: l10n.journalPinSetupTitle,
                    description: l10n.journalPinSetupDescription,
                    pin: state.pin,
                    hasError: state.error != null,
                    fill: AppPinKeyboardFill.subtle,
                    showHint: true,
                  ),
                  JournalGateConfirmPin() => JournalPinEntryView(
                    inTab: inTab,
                    title: l10n.journalPinConfirmTitle,
                    description: l10n.journalPinConfirmDescription,
                    pin: state.pin,
                    hasError: false,
                    fill: AppPinKeyboardFill.elevated,
                    showHint: false,
                  ),
                  JournalGateNeedUnlock() => JournalPinEntryView(
                    inTab: inTab,
                    appBarTitle: l10n.journalSecureLedgerTitle,
                    title: l10n.journalEnterPinTitle,
                    description: l10n.journalEnterPinDescription,
                    pin: state.pin,
                    hasError: state.error != null,
                    attemptsLeft: state.error?.attemptsLeft,
                    fill: AppPinKeyboardFill.elevated,
                    showHint: false,
                  ),
                  JournalGateChecking() ||
                  JournalGateSuccess() ||
                  JournalGateNetworkError() ||
                  JournalGateUnlocked() => const SizedBox.expand(),
                },
              ),
              if (inTab && (state.isSubmitting || state is JournalGateChecking))
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0xCC000000),
                    child: Center(child: AppCircularProgress(size: 28)),
                  ),
                ),
              if (inTab && state is JournalGateNetworkError)
                Center(
                  child: TextButton(
                    key: NavJournalKey.listRetryButton,
                    onPressed: () => context.read<JournalGateBloc>().add(
                      const JournalGateEvent.started(requirePin: true),
                    ),
                    child: Text(l10n.journalRetryCta),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _errorMessage(ApiException error) {
    if (error.message == 'account_mismatch') {
      return l10n.journalReauthAccountMismatchError;
    }
    return error.displayError(l10n);
  }
}
