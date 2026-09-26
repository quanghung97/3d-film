import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';

class NotificationPermissionContent extends StatelessWidget {
  const NotificationPermissionContent({
    required this.onOpenSettings,
    super.key,
  });

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = context.appColors.text.base.white;

    return Padding(
      key: NavProfileKey.notificationSettingsDialog,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          80.verticalSpace,
          Text(
            l10n.notificationPermissionSettingsTitle,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text1.semibold.copyWith(
              color: textColor,
            ),
          ),
          12.verticalSpace,
          Text(
            l10n.notificationPermissionSettingsDescription,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text4.copyWith(color: textColor),
          ),
          24.verticalSpace,
          AppButton(
            buttonKey: NavProfileKey.notificationSettingsOpen,
            label: l10n.notificationPermissionSettingsOpenAction,
            onPressed: onOpenSettings,
          ),
        ],
      ),
    );
  }
}
