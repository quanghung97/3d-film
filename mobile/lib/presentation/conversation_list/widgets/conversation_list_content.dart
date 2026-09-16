import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/presentation/conversation_list/keys/conversation_list_key.dart';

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
            itemCount: conversations.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) => _ConversationSummaryCard(
              conversation: conversations[index],
              onTap: () => onOpenConversation(conversations[index].id),
            ),
          ),
        ),
        if (isLoadingMore)
          Positioned(
            right: 0,
            bottom: 8.h,
            left: 0,
            child: const Center(
              child: AppCircularPropgress(
                key: ConversationListKey.loadMoreIndicator,
                size: 28,
              ),
            ),
          ),
      ],
    );
  }
}

class _ConversationSummaryCard extends StatelessWidget {
  const _ConversationSummaryCard({
    required this.conversation,
    required this.onTap,
  });

  final ConversationSummary conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme.body;

    return Semantics(
      button: true,
      label: '${conversation.title}: ${conversation.latestMessagePreview}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ConversationListKey.conversationItem(conversation.id),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Ink(
            decoration: BoxDecoration(
              color: colors.surface.card,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.text3.medium.copyWith(
                      color: colors.text.base.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    conversation.latestMessagePreview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: typography.text4Intrinsic.copyWith(
                      color: colors.text.base.whiteSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
