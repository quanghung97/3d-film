import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/login/keys/login_keys.dart';

class ReactivateAccountContent extends StatelessWidget {
  const ReactivateAccountContent({required this.onChoice, super.key});

  final ValueChanged<bool> onChoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = context.appColors.text.base.white;
    return Padding(
      key: LoginKey.reactivationDialog,
      padding: EdgeInsets.fromLTRB(24.w, 90.h, 24.w, 24.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.reactivateAccountTitle,
              textAlign: TextAlign.center,
              style: context.textTheme.body.text1.semibold.copyWith(
                color: color,
              ),
            ),
            12.verticalSpace,
            Text(
              l10n.reactivateAccountDescription,
              key: LoginKey.reactivationDescription,
              textAlign: TextAlign.center,
              style: context.textTheme.body.text4.copyWith(color: color),
            ),
            24.verticalSpace,
            AppButton(
              buttonKey: LoginKey.reactivateAccount,
              label: l10n.reactivateAccountConfirm,
              onPressed: () => onChoice(true),
            ),
            8.verticalSpace,
            AppButton(
              buttonKey: LoginKey.keepDeletion,
              label: l10n.reactivateAccountCancel,
              variant: AppButtonVariant.link,
              onPressed: () => onChoice(false),
            ),
          ],
        ),
      ),
    );
  }
}
