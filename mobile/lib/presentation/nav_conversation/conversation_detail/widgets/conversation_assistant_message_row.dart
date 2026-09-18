import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Renders one assistant markdown bubble aligned to the leading edge.
class ConversationAssistantMessageRow extends StatelessWidget {
  /// Creates an assistant message row.
  const ConversationAssistantMessageRow({required this.message, super.key});

  /// Server-backed assistant message to display.
  final ConversationMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final locale = Localizations.localeOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxBubbleWidth = math.max<double>(0, constraints.maxWidth - 32.r);
        final time = message.createdAt.toLocalizedTime(locale: locale);
        final semanticsLabel = message.isComplete
            ? l10n.conversationDetailMessageSemantics(
                l10n.conversationDetailPriestLabel,
                time,
                message.content,
              )
            : '${l10n.conversationDetailMessageSemantics(l10n.conversationDetailPriestLabel, time, message.content)}, ${l10n.conversationDetailIncomplete}';
        return Semantics(
          container: true,
          label: semanticsLabel,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.conversationDetailPriestLabel,
                      style: typography.body.text4Medium.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      key: ConversationDetailKey.messageBubble(message.id),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface.assistantBubble,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(AppRadius.xs),
                          topRight: Radius.circular(AppRadius.lg),
                          bottomLeft: Radius.circular(AppRadius.lg),
                          bottomRight: Radius.circular(AppRadius.lg),
                        ),
                        border: Border(
                          left: BorderSide(
                            color: colors.border.strong,
                            width: 3.w,
                          ),
                        ),
                      ),
                      child: AppStreamingMarkdown(
                        key: ConversationDetailKey.messageContent(message.id),
                        text: message.content,
                        isStreaming: message.status.isActive,
                        // Only an answer still being generated types itself
                        // out; history already on screen is shown whole.
                        revealText: message.status.isActive,
                        styleSheet: _markdownStyle(context),
                      ),
                    ),
                    if (!message.isComplete &&
                        message.status == ConversationMessageStatus.failed) ...[
                      SizedBox(height: 4.h),
                      Text(
                        l10n.conversationDetailIncomplete,
                        key: ConversationDetailKey.incompleteFooter(message.id),
                        style: typography.body.text5Intrinsic
                            .copyWith(color: colors.text.base.whiteSecondary)
                            .fontNormal,
                      ),
                    ],
                    SizedBox(height: 4.h),
                    Text(
                      time,
                      key: ConversationDetailKey.messageTimestamp(message.id),
                      style: typography.body.text5Intrinsic
                          .copyWith(color: colors.text.base.whiteSecondary)
                          .fontNormal,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final lineHeight = 1.4.h;
    final typography = AppTypography.of(context);
    final textColor = context.appColors.text.base.white;
    final body = typography.body.text4Intrinsic.copyWith(
      color: textColor,
      height: lineHeight,
    );
    final heading = typography.body.text4Medium.copyWith(
      color: textColor,
      height: lineHeight,
    );
    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      h1: heading,
      h2: heading,
      h3: heading,
      h4: heading,
      h5: heading,
      h6: heading,
      listBullet: body,
      a: body.copyWith(color: textColor, decoration: TextDecoration.underline),
      pPadding: EdgeInsets.zero,
      blockSpacing: 4.h,
    );
  }
}
