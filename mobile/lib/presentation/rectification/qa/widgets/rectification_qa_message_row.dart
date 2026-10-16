import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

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
        //* Author Section: the per-row `The Priest` / `You` caption
        //* (Figma `2174:25038` / `2174:25275`). The redesign moved this out
        //* of the old standalone `center-profile` header and onto every
        //* row, so the assistant rows carry `qaPriestName`.
        Text(
          isAssistant
              ? l10n.conversationDetailPriestLabel
              : l10n.conversationDetailYourLabel,
          key: RectificationKey.qaMessageAuthorLabel(message.id),
          style: context.textTheme.body.text4Intrinsic.medium.copyWith(
            color: context.appColors.text.base.white,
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
                  style: context.textTheme.body.text4Intrinsic.copyWith(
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
        style: context.textTheme.body.text5Intrinsic128.medium.copyWith(
          color: context.appColors.text.base.whiteSecondary,
        ),
      ),

      MessageDeliveryStatus.failed => InkWell(
        onTap: onRetry,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Text(
            l10n.commonSendFailedRetry,
            style: context.textTheme.body.text5Intrinsic128.medium.copyWith(
              color: context.appColors.status.error,
            ),
          ),
        ),
      ),
    };
  }
}

/// Assistant content rendered through [AppStreamingMarkdownV2].
class _AssistantBubbleContent extends StatelessWidget {
  const _AssistantBubbleContent({required this.message});

  final RectificationMessage message;

  static final _dividerPattern = RegExp(r'\n\s*---\s*\n');

  @override
  Widget build(BuildContext context) {
    final parts = message.content.split(_dividerPattern);
    final styleSheet = _markdownStyle(context);

    if (parts.length < 2) {
      return AppStreamingMarkdownV2(
        surface: AppMarkdownSurface.dark,
        text: message.content,
        revealText: false,
        isStreaming: message.isStreaming,
        bodyStyle: _markdownBodyStyle(context),
        styleSheet: styleSheet,
        indicatorColor: context.appColors.text.base.white,
      );
    }

    final dividerColor = context.appColors.action.primary.withValues(
      alpha: 0.3,
    );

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
          AppStreamingMarkdownV2(
            surface: AppMarkdownSurface.dark,
            text: parts[i],
            revealText: false,
            bodyStyle: _markdownBodyStyle(context),
            styleSheet: styleSheet,
          ),
        ],
      ],
    );
  }

  TextStyle _markdownBodyStyle(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme;

    // Figma `2174:25039` renders the assistant bubble's body in
    // `tx-base-white` on the dark fill, at Lora 400/14 with a 171.43% line.
    return typography.body.text4Bubble171.copyWith(
      color: colors.text.base.white,
    );
  }

  LifelightMarkdownStyleSheet _markdownStyle(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme;
    final textColor = colors.text.base.white;
    final body = _markdownBodyStyle(context);

    final strong = body.bold;

    return LifelightMarkdownStyleSheet(
      blockSpacing: AppSpacing.xs,
      strongStyle: strong,
      emphasisStyle: body.copyWith(fontStyle: FontStyle.italic),
      heading: HeadingStyle(
        showDivider: false,
        levelTextStyles: {
          1: typography.body.text2Intrinsic.bold.copyWith(color: textColor),
          2: typography.body.text3Intrinsic.bold.copyWith(color: textColor),
          3: strong,
        },
        levelPaddings: {
          1: EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
          2: EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
          3: EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
        },
      ),
      blockQuote: BlockQuoteStyle(
        barColor: colors.border.strong.withValues(alpha: 0.35),
        barWidth: 2,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        textStyle: body,
      ),
      list: ListStyle(
        bulletColor: body.color,
        markerTextStyle: body,
        indent: AppSpacing.lg,
        gapAfterMarker: AppSpacing.xs,
      ),
      table: TableStyle(
        borderColor: colors.border.strong.withValues(alpha: 0.2),
        cellPadding: EdgeInsets.all(AppSpacing.xs),
        headerTextStyle: strong,
      ),
      hr: HrStyle(color: colors.border.strong.withValues(alpha: 0.3)),
      link: LinkStyle(color: textColor, decoration: TextDecoration.underline),
    );
  }
}
