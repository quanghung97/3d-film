import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/notification_badge.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

/// Home greeting and notification-center entry point.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.user,
    required this.onNotificationTap,
    super.key,
  });

  final UserEntity? user;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<NotificationBadgeCubit, bool>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, hasUnreadNotifications) {
        return AppBarWrapper(
          hasLeading: false,
          titleStyle: context.textTheme.body.text1.medium.copyWith(
            color: context.appColors.text.base.white,
          ),
          descriptionStyle: context.textTheme.body.text4
              .copyWith(color: context.appColors.text.base.white)
              .fontNormal
              .medium,
          title: user?.name == null || user!.name.isNullOrEmpty
              ? l10n.homeGreetingFallback
              : l10n.homeGreeting(user!.name!),
          description: _birthDetails(context),

          trailing: NotificationBadge(
            onNotificationTap: onNotificationTap,
            hasUnreadNotifications: hasUnreadNotifications,
          ),
        );
      },
    );
  }

  String? _birthDetails(BuildContext context) {
    final birthDate = user?.birthDate;
    if (birthDate == null) return null;

    final hour = user?.birthHour;
    final minute = user?.birthMinute;
    if (hour == null || minute == null) {
      return birthDate.toStringWithPattern(
        patterns: 'MMMM, d yyyy',
        locale: Localizations.localeOf(context),
      );
    }

    final date = DateTime(
      birthDate.year,
      birthDate.month,
      birthDate.day,
      hour,
      minute,
    );

    return '${date.toStringWithPattern(patterns: 'MMMM, d yyyy', locale: Localizations.localeOf(context))} - ${date.toAmPmTime()}';
  }
}
