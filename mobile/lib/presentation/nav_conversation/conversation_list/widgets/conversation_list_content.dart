import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/mapper/conversation_group_mapper.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_group.dart';

/// Scrollable conversation summaries with refresh and cursor pagination.
class ConversationListContent extends StatelessWidget {
  const ConversationListContent({
    required this.conversations,
    required this.onOpenConversation,
    required this.onRefresh,
    required this.onLoadMore,
    required this.isLoadingMore,
    required this.canLoadMore,
    super.key,
  });

  final List<ConversationSummary> conversations;
  final ValueChanged<String> onOpenConversation;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;
  final bool canLoadMore;

  @override
  Widget build(BuildContext context) {
    final groups = ConversationGroupMapper.groupByDate(conversations);

    return Stack(
      children: [
        RefreshWrapper(
          onRefresh: onRefresh,
          onLoadMore: onLoadMore,
          isLoadingMore: isLoadingMore,
          canLoadMore: canLoadMore,
          child: ListView.separated(
            key: ConversationListKey.scrollable,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            itemCount: groups.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) => ConversationDateGroupSection(
              group: groups[index],
              onOpenTurn: onOpenConversation,
            ),
          ),
        ),
        if (isLoadingMore)
          Positioned(
            right: 0,
            bottom: 16.h,
            left: 0,
            child: const Center(
              child: AppCircularProgress(
                key: ConversationListKey.loadMoreIndicator,
                size: 28,
              ),
            ),
          ),
      ],
    );
  }
}
