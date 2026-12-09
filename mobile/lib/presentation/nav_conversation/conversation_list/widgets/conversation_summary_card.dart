import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:astara_markdown/astara_markdown.dart';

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
    final answer = conversation.latestMessagePreview.trim();
    final colors = context.appColors;

    final unread = conversation.hasUnreadReply;
    final ink = colors.text.base.whiteSecondary;

    return Semantics(
      button: true,
      child: InkWell(
        key: unread
            ? ConversationListKey.unreadConversation(conversation.id)
            : ConversationListKey.openedItem(conversation.id),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(4),
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              (unread
                      ? Assets.images.notificationEnvelopeSealed
                      : Assets.images.notificationEnvelopeOpened)
                  .image(
                    key: ConversationListKey.envelope(conversation.id),
                    width: context.w(40),
                    height: context.h(35),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.body.text4Medium.copyWith(
                              color: colors.text.base.white,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          conversation.createdAt.toAmPmTime(),
                          key: ConversationListKey.conversationTime(
                            conversation.id,
                          ),
                          style: context.textTheme.body.text5Mono.copyWith(
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                    if (answer.isNotEmpty) ...[
                      SizedBox(height: AppSpacing.sm),
                      AppMarkdown(
                        answer,
                        surface: AppMarkdownSurface.dark,
                        rendererKey: ConversationListKey.conversationPreview(
                          conversation.id,
                        ),
                        style: context.textTheme.body.text5Mono.copyWith(
                          color: ink,
                        ),
                        inlineCodeStyle: InlineCodeStyle(color: ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        styleSheet: AstaraMarkdownStyleSheet(
                          blockSpacing: 0,
                          heading: HeadingStyle(
                            textStyle: TextStyle(color: ink),
                          ),
                          strongStyle: TextStyle(color: ink),
                          emphasisStyle: TextStyle(color: ink),
                          link: LinkStyle(color: ink),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
