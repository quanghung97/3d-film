import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';

/// Home greeting and notification-center entry point.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.user,
    required this.hasUnreadNotifications,
    required this.onNotificationTap,
    super.key,
  });

  final UserEntity? user;
  final bool hasUnreadNotifications;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = user?.name?.trim();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name == null || name.isEmpty
                      ? l10n.homeGreetingFallback
                      : l10n.homeGreeting(name),
                  style: context.textTheme.body.text1.medium.copyWith(
                    color: context.appColors.text.base.white,
                  ),
                ),
                if (_birthDetails(context) case final birthDetails?) ...[
                  SizedBox(height: 2.h),
                  Text(
                    birthDetails,
                    style: context.textTheme.normal.text4.copyWith(
                      color: context.appColors.text.base.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Semantics(
            button: true,
            label: l10n.notificationScreenTitle,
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
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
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
                          top: 1.r,
                          right: 1.r,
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
          ),
        ],
      ),
    );
  }

  String? _birthDetails(BuildContext context) {
    final birthDate = user?.birthDate;
    if (birthDate == null) return null;

    final locale = Localizations.localeOf(context).toString();
    final hour = user?.birthHour;
    final minute = user?.birthMinute;
    if (hour == null || minute == null) {
      return DateFormat('MMMM, d yyyy', locale).format(birthDate);
    }

    return DateFormat('MMMM, d yyyy - hh:mm a', locale).format(
      DateTime(birthDate.year, birthDate.month, birthDate.day, hour, minute),
    );
  }
}
