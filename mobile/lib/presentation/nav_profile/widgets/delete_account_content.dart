import 'package:astara/common/widgets/dialog_bottom_sheet/account_confirmation_dialog.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DeleteAccountContent extends StatelessWidget {
  const DeleteAccountContent({required this.onDeleteConfirmed, super.key});

  final VoidCallback onDeleteConfirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors.text.base;
    final text = context.textTheme.body;
    return AccountConfirmationDialog(
      surfaceKey: NavProfileKey.deleteAccountDialog,
      title: l10n.deleteAccountConfirmTitle,
      titleKey: NavProfileKey.deleteAccountDialogTitle,
      closeKey: NavProfileKey.deleteAccountClose,
      scrollKey: NavProfileKey.deleteAccountBodyScroll,
      children: [
        Text(
          l10n.deleteAccountConfirmDescription,
          key: NavProfileKey.deleteAccountDescription,
          style: text.text4Intrinsic.copyWith(color: colors.white),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.xl),
        for (final item in [
          l10n.deleteAccountJournalData,
          l10n.deleteAccountAskHistory,
          l10n.deleteAccountSubscriptionData,
        ])
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Assets.icons.iconCheck.svg(
                  height: context.r(14),
                  width: context.r(14),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    item,
                    style: text.text5Intrinsic128.copyWith(
                      color: colors.whiteSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: AppSpacing.lg),
        AccountDialogAction(
          actionKey: NavProfileKey.deleteAccountConfirm,
          label: l10n.deleteAccountPermanently,
          onPressed: onDeleteConfirmed,
        ),
        SizedBox(height: AppSpacing.sm),
        AccountDialogAction(
          actionKey: NavProfileKey.deleteAccountCancel,
          label: l10n.commonCancel,
          style: AccountActionStyle.link,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
