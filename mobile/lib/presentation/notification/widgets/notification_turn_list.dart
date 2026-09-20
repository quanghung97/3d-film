import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_card.dart';

/// Loads, refreshes, and paginates the notification feed.
class NotificationTurnList extends StatelessWidget {
  const NotificationTurnList({
    required this.onOpenNotification,
    required this.onRefresh,
    required this.onLoadMore,
    super.key,
  });

  final ValueChanged<String> onOpenNotification;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationListBloc, NotificationListState>(
      builder: (context, state) {
        if (state.status.isLoading && state.notifications.isEmpty) {
          return const Center(
            child: AppCircularProgress(key: NotificationKey.loading),
          );
        }

        if (state.notifications.isEmpty) {
          if (state.status.isSuccess) return const _EmptyState();
          return const SizedBox.shrink();
        }

        return RefreshWrapper(
          onRefresh: onRefresh,
          onLoadMore: onLoadMore,
          isLoadingMore: state.isLoadingMore,
          canLoadMore: state.hasNextPage && !state.status.isLoading,
          child: ListView.separated(
            key: NotificationKey.scrollable,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
            itemCount: state.notifications.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final notification = state.notifications[index];
              //* Notification Card Section: renders unread and opened notices.
              return NotificationCard(
                notification: notification,
                onTap: () => onOpenNotification(notification.id),
              );
            },
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppLocalizations.of(context)!.notificationScreenEmpty,
        key: NotificationKey.emptyMessage,
        textAlign: TextAlign.center,
        style: context.textTheme.body.text3.copyWith(
          color: context.appColors.text.base.white,
        ),
      ),
    );
  }
}
