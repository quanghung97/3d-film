import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/presentation/conversation_list/keys/conversation_list_key.dart';

class ConversationSummaryCard extends StatelessWidget {
  const ConversationSummaryCard({
    required this.conversation,
    required this.onTap,
    super.key,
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
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  // The preview arrives as markdown; every inline style it
                  // produces inherits this dimmed color, so the whole preview
                  // recedes behind the title.
                  MarkdownPreview(
                    key: ConversationListKey.conversationPreview(
                      conversation.id,
                    ),
                    data: conversation.latestMessagePreview,
                    maxLines: 2,
                    style: typography.text4Intrinsic.copyWith(
                      color: colors.text.darkBlue.primary.withValues(
                        alpha: 0.6,
                      ),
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
