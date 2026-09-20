import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// One [RectificationMessage] rendered as a keyed conversation bubble.
class RectificationQaMessageRow extends StatelessWidget {
  const RectificationQaMessageRow({required this.message, super.key});

  final RectificationMessage message;

  @override
  Widget build(BuildContext context) {
    final isAssistant = message.author == RectificationMessageAuthor.assistant;

    return AppMessageBubble(
      key: RectificationKey.qaMessageBubble(message.id),
      alignment: isAssistant
          ? AppMessageBubbleAlignment.assistant
          : AppMessageBubbleAlignment.user,
      timestamp: message.createdAt.toHHMM,
      child: isAssistant
          ? _AssistantBubbleContent(message: message)
          : Text(
              message.content,
              style: context.textTheme.body.text4.medium.copyWith(
                color: context.appColors.text.darkBlue.primary,
              ),
            ),
    );
  }
}

/// Assistant content rendered through [AppStreamingMarkdown]. A two-run
/// message uses a divider between the markdown fragments.
class _AssistantBubbleContent extends StatelessWidget {
  const _AssistantBubbleContent({required this.message});

  final RectificationMessage message;

  static final _dividerPattern = RegExp(r'\n\s*---\s*\n');

  @override
  Widget build(BuildContext context) {
    final parts = message.content.split(_dividerPattern);
    final styleSheet = _markdownStyle(context);
    if (parts.length < 2) {
      return AppStreamingMarkdown(
        text: message.content,
        revealText: false,
        styleSheet: styleSheet,
      );
    }

    final dividerColor = context.appColors.border.strong.withValues(alpha: 0.3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: DecoratedBox(
                key: RectificationKey.qaMessageDivider(message.id),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: dividerColor)),
                ),
                child: const SizedBox(height: 0, width: double.infinity),
              ),
            ),
          AppStreamingMarkdown(
            text: parts[i],
            revealText: false,
            styleSheet: styleSheet,
          ),
        ],
      ],
    );
  }

  /// Keeps assistant markdown aligned with the dark-blue text used by the
  /// white assistant bubble, including table cells.
  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final textColor = context.appColors.text.darkBlue.primary;
    final body = context.textTheme.body.text4.medium.copyWith(color: textColor);
    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      pPadding: EdgeInsets.zero,
      tableHead: body.semibold,
      tableBody: body,
    );
  }
}
