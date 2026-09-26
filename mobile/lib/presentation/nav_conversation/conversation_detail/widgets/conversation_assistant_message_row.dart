import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Renders one assistant markdown bubble aligned to the leading edge.
class ConversationAssistantMessageRow extends StatelessWidget {
  /// Creates an assistant message row.
  const ConversationAssistantMessageRow({
    required this.message,
    this.retryUserMessageId,
    this.onRetry,
    super.key,
  });

  /// Server-backed assistant message to display.
  final ConversationMessage message;

  /// User message whose failed answer can be regenerated.
  final String? retryUserMessageId;

  /// Re-runs generation for [retryUserMessageId].
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final locale = Localizations.localeOf(context);
    final hasEmptyFailure =
        message.status == ConversationMessageStatus.failed &&
        message.content.trim().isEmpty;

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
                      message.status.isActive
                          ? l10n.conversationDetailPriestReadingLabel
                          : l10n.conversationDetailPriestLabel,
                      key: ConversationDetailKey.senderLabel(message.id),
                      style: typography.body.text4Medium.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),

                    SizedBox(height: 4.h),

                    DecoratedBox(
                      key: hasEmptyFailure
                          ? ConversationDetailKey.assistantFailure(message.id)
                          : null,
                      decoration: BoxDecoration(
                        color: colors.surface.assistantBubble,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(AppRadius.xs),
                          topRight: Radius.circular(AppRadius.lg),
                          bottomLeft: Radius.circular(AppRadius.lg),
                          bottomRight: Radius.circular(AppRadius.lg),
                        ),
                        border: Border.fromBorderSide(
                          BorderSide(
                            color: colors.text.yellow.primary.withValues(
                              alpha: 0.16,
                            ),
                          ),
                        ),
                      ),
                      child: Padding(
                        key: ConversationDetailKey.messageBubble(message.id),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        child: AppStreamingMarkdown(
                          key: ConversationDetailKey.messageContent(message.id),
                          text: message.content,
                          isStreaming: message.status.isActive,
                          revealText: message.status.isActive,
                          waitingLabel:
                              l10n.conversationDetailChartGuidanceLabel,
                          styleSheet: _markdownStyle(context),
                          isError: hasEmptyFailure,
                          errorSurface: StreamingErrorSurface.conversationDark,
                          onRetryWhenError: onRetry,
                        ),
                      ),
                    ),
                    if (!hasEmptyFailure &&
                        !message.isComplete &&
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
                    if (!hasEmptyFailure &&
                        message.status == ConversationMessageStatus.failed &&
                        retryUserMessageId != null &&
                        onRetry != null)
                      AppButton(
                        label: l10n.conversationDetailRetryGeneration,
                        onPressed: onRetry,
                        size: AppButtonSize.s,
                        variant: AppButtonVariant.link,
                        buttonKey: ConversationDetailKey.generationRetry(
                          retryUserMessageId!,
                        ),
                      ),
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

  /// Long-form markdown styling for a multi-paragraph Priest answer.
  ///
  /// Headings stay close to body size and lean on weight and leading space for
  /// hierarchy, so a long answer scans as conversation rather than an article.
  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    const lineHeight = 1.5;

    final typography = AppTypography.of(context);
    final colors = context.appColors;

    // 3 visual levels:
    // Heading / emphasis > body > supporting text.
    final headingColor = colors.text.base.white.withValues(alpha: 0.95);
    final bodyColor = colors.text.base.white.withValues(alpha: 0.84);

    final body = typography.body.text4Intrinsic.copyWith(
      color: bodyColor,
      height: lineHeight,
    );

    final heading = body.semibold.copyWith(color: headingColor);

    EdgeInsets headingPadding(double top) =>
        EdgeInsets.only(top: top, bottom: AppSpacing.xs);

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,

      h1: heading.copyWith(fontSize: body.fontSize! * 1.25),
      h2: heading.copyWith(fontSize: body.fontSize! * 1.15),
      h3: heading.copyWith(fontSize: body.fontSize! * 1.07),
      h4: heading,
      h5: heading,
      h6: heading,

      h1Padding: headingPadding(AppSpacing.md),
      h2Padding: headingPadding(AppSpacing.md),
      h3Padding: headingPadding(AppSpacing.sm),
      h4Padding: headingPadding(AppSpacing.sm),
      h5Padding: headingPadding(AppSpacing.sm),
      h6Padding: headingPadding(AppSpacing.sm),

      strong: body.bold.copyWith(color: headingColor),

      em: body.copyWith(
        fontStyle: FontStyle.italic,
        color: bodyColor.withValues(alpha: 0.9),
      ),

      listBullet: body.copyWith(color: headingColor),
      listIndent: AppSpacing.lg,
      listBulletPadding: EdgeInsets.only(right: AppSpacing.sm),

      blockquote: body.copyWith(
        color: colors.text.base.white.withValues(alpha: 0.72),
        fontStyle: FontStyle.italic,
      ),
      blockquotePadding: EdgeInsets.only(
        left: AppSpacing.md, // 12.r
        top: AppSpacing.xs, // 4.r
        bottom: AppSpacing.xs,
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: colors.border.secondary, width: 2.w),
        ),
      ),

      tableHead: body.semibold.copyWith(color: headingColor),
      tableBody: body,

      a: body.copyWith(
        color: headingColor,
        decoration: TextDecoration.underline,
        decorationColor: headingColor.withValues(alpha: 0.6),
      ),

      pPadding: EdgeInsets.zero,
      blockSpacing: 10.r,
    );
  }
}
