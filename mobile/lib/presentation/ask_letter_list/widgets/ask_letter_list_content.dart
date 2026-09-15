import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_letter_group_mapper.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_letter_date_group_section.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';

/// Scrollable, local-date-grouped Ask letters content.
class AskLetterListContent extends StatelessWidget {
  const AskLetterListContent({
    required this.turns,
    required this.onOpenTurn,
    required this.onRefresh,
    required this.onLoadMore,
    this.isLoadingMore = false,
    this.canLoadMore = true,
    super.key,
  });

  final List<AskTurnEntity> turns;
  final ValueChanged<String> onOpenTurn;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;
  final bool canLoadMore;

  @override
  Widget build(BuildContext context) {
    final groups = AskLetterGroupMapper.groupByDate(turns);

    return Stack(
      children: [
        RefreshWrapper(
          onRefresh: onRefresh,
          onLoadMore: onLoadMore,
          isLoadingMore: isLoadingMore,
          canLoadMore: canLoadMore,
          child: ListView.separated(
            key: AskConversationListKey.scrollable,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: 12.h, bottom: 24.h),
            itemCount: groups.length,
            separatorBuilder: (_, _) => SizedBox(height: 24.h),
            itemBuilder: (context, index) => AskLetterDateGroupSection(
              group: groups[index],
              onOpenTurn: onOpenTurn,
            ),
          ),
        ),
        if (isLoadingMore)
          Positioned(
            left: 0,
            right: 0,
            bottom: 8.h,
            child: Center(
              child: AppCircularPropgress(
                key: AskConversationListKey.loadMoreIndicator,
                size: 28.r,
              ),
            ),
          ),
      ],
    );
  }
}
