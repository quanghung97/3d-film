import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_waiting_phase.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Renders one assistant markdown bubble aligned to the leading edge.
class ConversationAssistantMessageRow extends StatefulWidget {
  /// Creates an assistant message row.
  const ConversationAssistantMessageRow({
    required this.message,
    this.retryUserMessageId,
    this.onRetry,
    this.onRendered,
    super.key,
  });

  /// Server-backed assistant message to display.
  final ConversationMessage message;

  /// User message whose failed answer can be regenerated.
  final String? retryUserMessageId;

  /// Re-runs generation for [retryUserMessageId].
  final VoidCallback? onRetry;
  final VoidCallback? onRendered;

  @override
  State<ConversationAssistantMessageRow> createState() =>
      _ConversationAssistantMessageRowState();
}

class _ConversationAssistantMessageRowState
    extends State<ConversationAssistantMessageRow> {
  final _random = math.Random();
  final _remainingMessages = <int>[];
  Timer? _waitingTimer;
  Duration _waitingElapsed = Duration.zero;
  ConversationWaitingPhase _waitingPhase = ConversationWaitingPhase.general;
  int _waitingMessage = -1;

  bool get _isWaiting =>
      widget.message.status.isActive && widget.message.content.isEmpty;

  @override
  void initState() {
    super.initState();
    _syncWaiting();
  }

  @override
  void didUpdateWidget(covariant ConversationAssistantMessageRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.id != widget.message.id) {
      _waitingTimer?.cancel();
      _waitingTimer = null;
    }
    _syncWaiting();
  }

  @override
  void dispose() {
    _waitingTimer?.cancel();
    super.dispose();
  }

  void _syncWaiting() {
    if (!_isWaiting) {
      _waitingTimer?.cancel();
      _waitingTimer = null;
      return;
    }
    if (_waitingTimer != null) return;
    _waitingElapsed = Duration.zero;
    _waitingPhase = ConversationWaitingPhase.general;
    _waitingMessage = -1;
    _remainingMessages.clear();
    _pickWaitingMessage();
    _scheduleWaitingMessage();
  }

  void _pickWaitingMessage() {
    if (_remainingMessages.isEmpty) {
      _remainingMessages.addAll(
        List.generate(_waitingPhase.messageCount, (index) => index)
          ..shuffle(_random),
      );
      if (_remainingMessages.last == _waitingMessage) {
        final first = _remainingMessages.first;
        _remainingMessages[0] = _remainingMessages.last;
        _remainingMessages[_remainingMessages.length - 1] = first;
      }
    }
    _waitingMessage = _remainingMessages.removeLast();
  }

  void _scheduleWaitingMessage() {
    final delay = Duration(milliseconds: 3500 + _random.nextInt(2001));
    _waitingTimer = Timer(delay, () {
      setState(() {
        _waitingElapsed += delay;
        final phase = ConversationWaitingPhase.at(_waitingElapsed);
        if (phase != _waitingPhase) {
          _waitingPhase = phase;
          _waitingMessage = -1;
          _remainingMessages.clear();
        }
        _pickWaitingMessage();
      });
      _scheduleWaitingMessage();
    });
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final onRetry = widget.onRetry;
    final onRendered = widget.onRendered;
    final retryUserMessageId = widget.retryUserMessageId;
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final hasEmptyFailure =
        message.status == ConversationMessageStatus.failed &&
        message.content.trim().isEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxBubbleWidth = math.max<double>(0, constraints.maxWidth - 32.r);
        final time = message.createdAt.toAmPmTime();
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
                        child: AppStreamingMarkdownV2(
                          key: ConversationDetailKey.messageContent(message.id),
                          surface: AppMarkdownSurface.dark,
                          text: message.content,
                          isStreaming: message.status.isActive,
                          revealText: message.status.isActive,
                          waitingLabel: _isWaiting
                              ? _waitingPhase.messages(l10n)[_waitingMessage]
                              : null,
                          bodyStyle: _markdownBodyStyle(context),
                          styleSheet: _markdownStyle(context),
                          isError: hasEmptyFailure,
                          errorSurface: StreamingErrorSurface.conversationDark,
                          onRetryWhenError: onRetry,
                          onCompleted:
                              message.status ==
                                      ConversationMessageStatus.completed &&
                                  message.isComplete
                              ? onRendered
                              : null,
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
                          retryUserMessageId,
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
  TextStyle _markdownBodyStyle(BuildContext context) {
    const lineHeight = 1.5;

    final typography = AppTypography.of(context);
    final colors = context.appColors;

    final bodyColor = colors.text.base.white.withValues(alpha: 0.84);

    return typography.body.text4Intrinsic.copyWith(
      color: bodyColor,
      height: lineHeight,
    );
  }

  LifelightMarkdownStyleSheet _markdownStyle(BuildContext context) {
    final body = _markdownBodyStyle(context);
    final colors = context.appColors;
    final headingColor = colors.text.base.white.withValues(alpha: 0.95);

    final heading = body.semibold.copyWith(color: headingColor);

    EdgeInsets headingPadding(double top) =>
        EdgeInsets.only(top: top, bottom: AppSpacing.xs);

    return LifelightMarkdownStyleSheet(
      blockSpacing: 10.r,
      strongStyle: body.bold.copyWith(color: headingColor),
      emphasisStyle: body.copyWith(
        fontStyle: FontStyle.italic,
        color: body.color!.withValues(alpha: 0.9),
      ),
      heading: HeadingStyle(
        showDivider: false,
        levelTextStyles: {
          1: heading.copyWith(fontSize: body.fontSize! * 1.25),
          2: heading.copyWith(fontSize: body.fontSize! * 1.15),
          3: heading.copyWith(fontSize: body.fontSize! * 1.07),
          4: heading,
          5: heading,
          6: heading,
        },
        levelPaddings: {
          1: headingPadding(AppSpacing.md),
          2: headingPadding(AppSpacing.md),
          3: headingPadding(AppSpacing.sm),
          4: headingPadding(AppSpacing.sm),
          5: headingPadding(AppSpacing.sm),
          6: headingPadding(AppSpacing.sm),
        },
      ),
      list: ListStyle(
        bulletColor: headingColor,
        markerTextStyle: body.copyWith(color: headingColor),
        indent: AppSpacing.lg,
        gapAfterMarker: AppSpacing.sm,
      ),
      blockQuote: BlockQuoteStyle(
        barColor: colors.border.secondary,
        barWidth: 2.w,
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          top: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        textStyle: body.copyWith(
          color: colors.text.base.white.withValues(alpha: 0.72),
          fontStyle: FontStyle.italic,
        ),
      ),
      table: TableStyle(
        headerTextStyle: body.semibold.copyWith(color: headingColor),
      ),
      link: LinkStyle(
        color: headingColor,
        decoration: TextDecoration.underline,
        decorationColor: headingColor.withValues(alpha: 0.6),
      ),
    );
  }
}
