import 'package:flutter/material.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class LogoutConfirmContent extends StatelessWidget {
  const LogoutConfirmContent({required this.onLogoutConfirmed, super.key});

  final VoidCallback onLogoutConfirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final defaultColor = context.appColors.text.base.white;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: .center,
        children: [
          80.verticalSpace,
          Text(
            l10n.logoutConfirmTitle,
            style: context.textTheme.body.text1.semibold.copyWith(
              color: defaultColor,
            ),
            textAlign: .center,
          ),
          12.verticalSpace,
          Text(
            l10n.logoutConfirmDescription,
            style: context.textTheme.body.text4.copyWith(color: defaultColor),
            textAlign: .center,
          ),
          24.verticalSpace,
          AppButton(
            key: NavProfileKey.logoutConfirm,
            label: l10n.settingsLogoutTitle,
            onPressed: onLogoutConfirmed,
          ),
          8.verticalSpace,
          AppButton(
            label: l10n.logoutConfirmStay,
            variant: AppButtonVariant.link,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
