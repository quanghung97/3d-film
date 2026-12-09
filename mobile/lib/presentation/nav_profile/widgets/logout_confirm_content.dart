import 'package:astara/common/widgets/dialog_bottom_sheet/account_confirmation_dialog.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:flutter/material.dart';

class LogoutConfirmContent extends StatelessWidget {
  const LogoutConfirmContent({required this.onLogoutConfirmed, super.key});

  final VoidCallback onLogoutConfirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AccountConfirmationDialog(
      surfaceKey: NavProfileKey.logoutDialog,
      title: l10n.settingsLogoutTitle,
      closeKey: NavProfileKey.logoutClose,
      children: [
        Text(
          l10n.logoutConfirmTitle,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text2Intrinsic.copyWith(
            color: const Color(0xFFEEEEEE),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          l10n.logoutConfirmDescription,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text4Intrinsic.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        AccountDialogAction(
          actionKey: NavProfileKey.logoutStay,
          label: l10n.logoutConfirmStay,
          style: AccountActionStyle.stay,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SizedBox(height: AppSpacing.sm),
        AccountDialogAction(
          actionKey: NavProfileKey.logoutConfirm,
          label: l10n.settingsLogoutTitle,
          style: AccountActionStyle.link,
          onPressed: onLogoutConfirmed,
        ),
      ],
    );
  }
}
