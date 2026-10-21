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

    return LayoutBuilder(
      builder: (context, constraints) {
        final artworkScale = constraints.maxWidth / 712;
        return Column(
          key: NavProfileKey.deleteAccountDialog,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The title stays above the artwork divider; only the body scrolls.
            SizedBox(
              height: 252 * artworkScale,
              child: Padding(
                padding: EdgeInsets.fromLTRB(32, 104 * artworkScale, 32, 12),
                child: Center(
                  child: SizedBox(
                    key: NavProfileKey.deleteAccountTitleViewport,
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: constraints.maxWidth - 64,
                        child: Text(
                          l10n.deleteAccountConfirmTitle,
                          key: NavProfileKey.deleteAccountDialogTitle,
                          style: context.textTheme.body.text2.semibold.copyWith(
                            color: defaultColor,
                          ),
                          textAlign: .center,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 60),
                child: SingleChildScrollView(
                  key: NavProfileKey.deleteAccountBodyScroll,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.deleteAccountConfirmDescription,
                        key: NavProfileKey.deleteAccountDescription,
                        style: context.textTheme.body.text4Intrinsic.copyWith(
                          color: defaultColor,
                        ),
                        textAlign: .center,
                      ),
                      const SizedBox(height: 12),
                      _CheckListItem.journalData(l10n),
                      const SizedBox(height: 8),
                      _CheckListItem.askHistory(l10n),
                      const SizedBox(height: 8),
                      _CheckListItem.subscriptions(l10n),
                      const SizedBox(height: 24),
                      AppButton(
                        buttonKey: NavProfileKey.deleteAccountConfirm,
                        label: l10n.deleteAccountPermanently,
                        wrapLabel: true,
                        onPressed: onDeleteConfirmed,
                      ),
                      const SizedBox(height: 4),
                      AppButton(
                        buttonKey: NavProfileKey.deleteAccountCancel,
                        label: l10n.commonCancel,
                        wrapLabel: true,
                        variant: AppButtonVariant.link,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
