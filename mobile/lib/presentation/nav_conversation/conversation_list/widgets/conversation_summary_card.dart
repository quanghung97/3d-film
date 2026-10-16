import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/markdown/app_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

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

    // Figma `1315:13777` / component `1305:11559`: sealed unread letter.
    if (conversation.hasUnreadReply) {
      return Semantics(
        button: true,
        container: true,
        label: conversation.title,
        child: GestureDetector(
          key: ConversationListKey.unreadConversation(conversation.id),
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 358 / 131,
            child: Assets.images.askLetterSealedEnvelope.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          key: ConversationListKey.openedItem(conversation.id),
          height: answer.isEmpty ? 80.h : null,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: AppCardBg.dark()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Assets.icons.iconLetter.image(
                      width: 48.w,
                      height: 40.h,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            conversation.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.body.text3.semibold
                                .copyWith(color: colors.text.base.white),
                          ),
                          if (answer.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            AppMarkdown(
                              answer,
                              surface: AppMarkdownSurface.dark,
                              rendererKey:
                                  ConversationListKey.conversationPreview(
                                    conversation.id,
                                  ),
                              style: context.textTheme.body.text4.copyWith(
                                color: colors.text.base.white.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              inlineCodeStyle: InlineCodeStyle(
                                color: colors.text.base.white.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.start,
                              styleSheet: LifelightMarkdownStyleSheet(
                                blockSpacing: 0,
                                heading: HeadingStyle(
                                  textStyle: TextStyle(
                                    color: colors.text.base.white.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                ),
                                strongStyle: TextStyle(
                                  color: colors.text.base.white.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                emphasisStyle: TextStyle(
                                  color: colors.text.base.white.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                                link: LinkStyle(
                                  color: colors.text.base.white.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      key: ConversationListKey.conversationTime(
                        conversation.id,
                      ),
                      conversation.createdAt.toAmPmTime(),
                      style: context.textTheme.body.text4
                          .copyWith(color: colors.text.base.white)
                          .fontNormal,
                    ),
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
