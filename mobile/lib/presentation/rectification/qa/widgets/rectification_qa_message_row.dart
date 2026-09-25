import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// One [RectificationMessage] rendered as a keyed conversation bubble.
class RectificationQaMessageRow extends StatelessWidget {
  const RectificationQaMessageRow({
    required this.message,
    this.onRetry,
    super.key,
  });

  final RectificationMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isAssistant = message.author == RectificationMessageAuthor.assistant;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: isAssistant
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Text(
          isAssistant
              ? l10n.conversationDetailPriestLabel
              : l10n.conversationDetailYourLabel,
          style: context.textTheme.body.text4Medium.copyWith(
            color: context.appColors.text.darkBlue.primary,
          ),
        ),
        SizedBox(height: 4.h),
        AppMessageBubble(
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
        ),
        if (!isAssistant) ...[
          SizedBox(height: 4.h),
          _UserDeliveryStatus(
            status: message.deliveryStatus,
            onRetry: onRetry,
            l10n: l10n,
          ),
        ],
      ],
    );
  }
}

class _UserDeliveryStatus extends StatelessWidget {
  const _UserDeliveryStatus({
    required this.status,
    required this.onRetry,
    required this.l10n,
  });

  final MessageDeliveryStatus status;
  final VoidCallback? onRetry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      MessageDeliveryStatus.sent => const SizedBox.shrink(),

      MessageDeliveryStatus.sending => Text(
        l10n.commonSending,
        style: context.textTheme.body.text5.medium.copyWith(
          color: context.appColors.text.placeholder,
        ),
      ),

      MessageDeliveryStatus.failed => InkWell(
        onTap: onRetry,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Text(
            l10n.commonSendFailedRetry,
            style: context.textTheme.body.text5.medium.copyWith(
              color: context.appColors.status.error,
            ),
          ),
        ),
      ),
    };
  }
}

/// Assistant content rendered through [AppStreamingMarkdown].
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
        isStreaming: message.isStreaming,
        styleSheet: styleSheet,
        indicatorColor: context.appColors.text.darkBlue.primary,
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

  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme;
    final textColor = colors.text.darkBlue.primary;

    final body = typography.body.text4.medium.copyWith(
      color: textColor,
      height: 1.4,
    );

    final strong = typography.body.text4.bold.copyWith(
      color: textColor,
      height: 1.4,
    );

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      pPadding: EdgeInsets.only(bottom: AppSpacing.xs),
      strong: strong,
      listBullet: body,
      listIndent: AppSpacing.lg,
      listBulletPadding: EdgeInsets.only(right: AppSpacing.xs),
      h1: typography.body.text2.bold.copyWith(color: textColor, height: 1.3),
      h2: typography.body.text3.bold.copyWith(color: textColor, height: 1.35),
      h3: strong,
      h1Padding: EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      h2Padding: EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      h3Padding: EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
      blockquote: body,
      blockquotePadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: colors.border.strong.withValues(alpha: 0.35),
            width: 2,
          ),
        ),
      ),
      tableHead: strong,
      tableBody: body,
      tableCellsPadding: EdgeInsets.all(AppSpacing.xs),
      tableBorder: TableBorder.all(
        color: colors.border.strong.withValues(alpha: 0.2),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.border.strong.withValues(alpha: 0.3)),
        ),
      ),
    );
  }
}
