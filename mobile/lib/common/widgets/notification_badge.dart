import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';

class NotificationBadge extends StatelessWidget {
  const NotificationBadge({
    required this.onNotificationTap,
    required this.hasUnreadNotifications,
    super.key,
  });

  final VoidCallback onNotificationTap;
  final bool hasUnreadNotifications;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.notificationScreenTitle,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          key: HomeKey.notificationButton,
          customBorder: const CircleBorder(),
          onTap: onNotificationTap,
          child: Ink(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 18.r,
                    color: context.appColors.text.base.whiteSecondary,
                  ),
                ),
                if (hasUnreadNotifications)
                  Positioned(
                    top: 10.h,
                    right: 0,
                    child: Container(
                      key: HomeKey.notificationBadge,
                      width: 8.r,
                      height: 8.r,
                      decoration: BoxDecoration(
                        color: context.appColors.status.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
