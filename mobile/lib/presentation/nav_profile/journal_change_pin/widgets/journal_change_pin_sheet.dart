import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/app_pin_indicator/app_pin_indicator.dart';
import 'package:lifelight/common/widgets/app_pin_keyboard/app_pin_keyboard.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

/// Change-PIN sheet (S-07-01 §4a, UC-JOUR-W-03).
///
/// Collects the three PINs one after another on a single sheet: the numeric
/// keypad fills one field at a time, so three simultaneous boxes would leave
/// two of them inert.
///
/// [onForgotPin] and [onLocked] are supplied by the caller rather than being
/// navigated here, so this widget stays a leaf that the profile screen can
/// mount without a router.
class JournalChangePinSheet extends StatelessWidget {
  const JournalChangePinSheet({
    required this.onForgotPin,
    required this.onLocked,
    required this.onChanged,
    super.key,
  });

  /// "Forgot your PIN?" — hands off to the gate's re-auth flow.
  final VoidCallback onForgotPin;

  /// Three wrong current-PIN attempts locked the journal; carries the deadline.
  final ValueChanged<DateTime> onLocked;

  /// The PIN was changed; the sheet should close and confirm.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return BlocConsumer<JournalChangePinBloc, JournalChangePinState>(
      listenWhen: (previous, current) =>
          previous.isSuccess != current.isSuccess ||
          previous.lockedUntil != current.lockedUntil,
      listener: (context, state) {
        if (state.lockedUntil != null) {
          onLocked(state.lockedUntil!);
          return;
        }
        if (state.isSuccess) onChanged();
      },
      builder: (context, state) {
        final bloc = context.read<JournalChangePinBloc>();
        final numberKeys = {
          for (var digit = 0; digit <= 9; digit++)
            digit: NavProfileKey.changePinDigit(digit),
        };

        return Padding(
          key: NavProfileKey.changePinSheet,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.journalChangePinTitle,
                style: context.textTheme.body.text2.copyWith(
                  color: colors.text.base.white,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                _stepLabel(l10n, state.step),
                key: NavProfileKey.changePinTitle,
                textAlign: TextAlign.center,
                style: context.textTheme.body.text4Intrinsic.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              AppPinIndicator(
                key: NavProfileKey.changePinIndicator,
                value: state.pin,
                hasError: state.error != null,
              ),
              if (state.error != null) ...[
                SizedBox(height: AppSpacing.sm),
                Text(
                  _errorMessage(l10n, state),
                  key: NavProfileKey.changePinError,
                  textAlign: TextAlign.center,
                  style: context.textTheme.body.text4Intrinsic.copyWith(
                    color: colors.status.error,
                  ),
                ),
              ],
              SizedBox(height: AppSpacing.lg),
              AppPinKeyboard(
                key: NavProfileKey.changePinKeypad,
                enabled: !state.submitting,
                numberKeys: numberKeys,
                deleteKey: NavProfileKey.changePinDelete,
                onNumberPressed: (digit) =>
                    bloc.add(JournalChangePinEvent.digitEntered(digit)),
                onDeletePressed: () =>
                    bloc.add(const JournalChangePinEvent.deletePressed()),
              ),
              SizedBox(height: AppSpacing.md),
              TextButton(
                key: NavProfileKey.changePinForgotButton,
                onPressed: state.submitting ? null : onForgotPin,
                child: Text(
                  l10n.journalChangePinForgotCta,
                  style: context.textTheme.body.text4Intrinsic.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _stepLabel(AppLocalizations l10n, JournalChangePinStep step) =>
      switch (step) {
        JournalChangePinStep.current => l10n.journalChangePinCurrentStep,
        JournalChangePinStep.newPin => l10n.journalChangePinNewStep,
        JournalChangePinStep.confirm => l10n.journalChangePinConfirmStep,
      };

  String _errorMessage(AppLocalizations l10n, JournalChangePinState state) =>
      switch (state.error) {
        JournalChangePinError.mismatch => l10n.journalChangePinMismatchError,
        JournalChangePinError.wrongCurrentPin =>
          l10n.journalChangePinWrongCurrentError,
        // The sheet closes on a lockout, so this is only ever a brief frame.
        JournalChangePinError.locked => l10n.apiErrorGeneric,
        JournalChangePinError.unknown ||
        null => state.apiError?.displayError(l10n) ?? l10n.apiErrorGeneric,
      };
}
