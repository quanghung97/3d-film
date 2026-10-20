import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

class DeleteAccountContent extends StatelessWidget {
  const DeleteAccountContent({required this.onDeleteConfirmed, super.key});

  final VoidCallback onDeleteConfirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final defaultColor = context.appColors.text.base.white;

    return Container(
      key: NavProfileKey.deleteAccountDialog,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            90.verticalSpace,
            Text(
              l10n.deleteAccountConfirmTitle,
              style: context.textTheme.body.text1.semibold.copyWith(
                color: defaultColor,
              ),
              textAlign: .center,
            ),
            12.verticalSpace,
            Text(
              l10n.deleteAccountConfirmDescription,
              key: NavProfileKey.deleteAccountDescription,
              style: context.textTheme.body.text5.copyWith(color: defaultColor),
              textAlign: .center,
            ),
            12.verticalSpace,
            _CheckListItem.journalData(l10n),
            8.verticalSpace,
            _CheckListItem.askHistory(l10n),
            8.verticalSpace,
            _CheckListItem.subscriptions(l10n),
            24.verticalSpace,
            AppButton(
              buttonKey: NavProfileKey.deleteAccountConfirm,
              label: l10n.deleteAccountPermanently,
              onPressed: onDeleteConfirmed,
            ),
            8.verticalSpace,
            AppButton(
              buttonKey: NavProfileKey.deleteAccountCancel,
              label: l10n.commonCancel,
              variant: AppButtonVariant.link,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }
}

class _CheckListItem extends StatelessWidget {
  const _CheckListItem({required this.text});

  final String text;

  // The copy is passed in by the caller, which has a BuildContext, rather
  // than read from a context-free global.
  factory _CheckListItem.journalData(AppLocalizations l10n) =>
      _CheckListItem(text: l10n.deleteAccountJournalData);

  factory _CheckListItem.askHistory(AppLocalizations l10n) =>
      _CheckListItem(text: l10n.deleteAccountAskHistory);

  factory _CheckListItem.subscriptions(AppLocalizations l10n) =>
      _CheckListItem(text: l10n.deleteAccountSubscriptionData);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Assets.icons.iconCheck.svg(height: 10.r, width: 10.r),
          8.horizontalSpace,
          Expanded(
            child: Text(
              text,
              style: context.textTheme.body.text5.copyWith(
                color: context.appColors.text.base.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
