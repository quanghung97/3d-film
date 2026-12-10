import 'package:astara/common/widgets/dialog_bottom_sheet/account_confirmation_dialog.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/login/keys/login_keys.dart';
import 'package:flutter/material.dart';

class ReactivateAccountContent extends StatelessWidget {
  const ReactivateAccountContent({required this.onChoice, super.key});

  final ValueChanged<bool> onChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AccountConfirmationDialog(
      surfaceKey: LoginKey.reactivationDialog,
      title: l10n.reactivateAccountTitle,
      titleKey: LoginKey.reactivationTitle,
      closeKey: LoginKey.reactivationClose,
      children: [
        Text(
          l10n.reactivateAccountDescription,
          key: LoginKey.reactivationDescription,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text4Intrinsic.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        AccountDialogAction(
          actionKey: LoginKey.reactivateAccount,
          label: l10n.reactivateAccountConfirm,
          style: AccountActionStyle.stay,
          onPressed: () => onChoice(true),
        ),
        SizedBox(height: AppSpacing.sm),
        AccountDialogAction(
          actionKey: LoginKey.keepDeletion,
          label: l10n.reactivateAccountCancel,
          style: AccountActionStyle.link,
          onPressed: () => onChoice(false),
        ),
      ],
    );
  }
}
