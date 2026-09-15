import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_ask_turn_card.dart';

/// Loads, refreshes, and paginates Ask letters in the notification center.
class NotificationTurnList extends StatelessWidget {
  const NotificationTurnList({
    required this.onOpenTurn,
    required this.onRefresh,
    required this.onLoadMore,
    super.key,
  });

  final ValueChanged<String> onOpenTurn;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AskLetterListBloc, AskLetterListState>(
      builder: (context, state) {
        if (state.status.isLoading && state.turns.isEmpty) {
          return const Center(
            child: AppCircularPropgress(key: NotificationKey.loading),
          );
        }

        if (state.turns.isEmpty) {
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
            itemCount: state.turns.length,
            separatorBuilder: (_, _) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              //* Notification Ask Turn Card Section: Renders unopened and opened Ask replies.
              return NotificationAskTurnCard(
                turn: state.turns[index],
                onTap: () => onOpenTurn(state.turns[index].id),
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
