import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/pending_conversation_message.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_accepted_seed_preview.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_assistant_message_row.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_generation_retry_row.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_older_page_indicator.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_user_message_row.dart';

/// Chronological lazy message list with anchored older-page prepending.
class ConversationMessageList extends StatefulWidget {
  /// Creates the Conversation transcript viewport.
  const ConversationMessageList({
    required this.messages,
    required this.scrollController,
    required this.onOlderMessagesRequested,
    required this.isLoadingOlder,
    required this.hasOlderMessages,
    required this.olderPageError,
    this.pendingUserMessage,
    this.pendingUserMessageFailed = false,
    this.onRetryPendingUserMessage,
    this.acceptedSeed,
    this.retryableUserMessageId,
    this.onRetryGeneration,
    this.onAssistantRendered,
    super.key,
  });

  /// Currently loaded messages in chronological display order.
  final List<ConversationMessage> messages;

  /// Controller owned by the route screen.
  final ScrollController scrollController;

  /// Called when the viewport reaches the older-page threshold.
  final VoidCallback onOlderMessagesRequested;

  /// Whether an older page is loading.
  final bool isLoadingOlder;

  /// Whether another older page is available.
  final bool hasOlderMessages;

  /// Whether the last older-page request failed.
  final bool olderPageError;

  /// Optional accepted user message awaiting authoritative metadata.
  final ConversationAcceptedSeed? acceptedSeed;

  /// Trailing user message whose generation failed and can be re-run.
  final String? retryableUserMessageId;

  /// Re-runs the failed generation for [retryableUserMessageId].
  final VoidCallback? onRetryGeneration;
  final ValueChanged<String>? onAssistantRendered;

  /// Optimistic user message shown immediately after Submit,
  /// before the server has accepted the conversation.
  final PendingConversationMessage? pendingUserMessage;

  /// Whether the optimistic POST failed and can be retried.
  final bool pendingUserMessageFailed;

  /// Retries the optimistic message using the same client id.
  final VoidCallback? onRetryPendingUserMessage;

  @override
  State<ConversationMessageList> createState() =>
      _ConversationMessageListState();
}

class _ConversationMessageListState extends State<ConversationMessageList> {
  static const _topThreshold = 96.0;
  double? _oldMaxScrollExtent;
  double? _oldScrollOffset;

  @override
  void didUpdateWidget(covariant ConversationMessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_hasPrependedMessages(oldWidget)) return;
    final position = widget.scrollController.hasClients
        ? widget.scrollController.position
        : null;
    _oldMaxScrollExtent = position?.maxScrollExtent;
    _oldScrollOffset = position?.pixels;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          _oldMaxScrollExtent == null ||
          _oldScrollOffset == null ||
          !widget.scrollController.hasClients) {
        return;
      }
      final position = widget.scrollController.position;
      final delta = position.maxScrollExtent - _oldMaxScrollExtent!;
      final target = (_oldScrollOffset! + delta).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      widget.scrollController.jumpTo(target);
      _oldMaxScrollExtent = null;
      _oldScrollOffset = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pendingUserMessage = widget.pendingUserMessage;
    final pendingClientMessageId = pendingUserMessage?.clientMessageId;

    final showPendingUserMessage =
        pendingUserMessage != null &&
        pendingClientMessageId != null &&
        widget.acceptedSeed == null;

    final showSeed =
        !showPendingUserMessage &&
        widget.acceptedSeed != null &&
        !widget.messages.any(
          (message) => message.id == widget.acceptedSeed!.userMessageId,
        );

    final retryUserMessageId = widget.retryableUserMessageId;

    final showRetry =
        !showPendingUserMessage &&
        !showSeed &&
        retryUserMessageId != null &&
        widget.onRetryGeneration != null;

    final trailingItems = <Widget>[
      if (showPendingUserMessage)
        ConversationUserMessageRow.pending(
          key: ValueKey('pending-user-$pendingClientMessageId'),
          clientMessageId: pendingClientMessageId,
          content: pendingUserMessage.content,
          quote: pendingUserMessage.quote,
          hasFailed: widget.pendingUserMessageFailed,
          onRetry: widget.onRetryPendingUserMessage,
        ),

      if (showSeed)
        ConversationAcceptedSeedPreview(
          key: ConversationDetailKey.acceptedSeed,
          seed: widget.acceptedSeed!,
        ),

      if (showRetry)
        ConversationGenerationRetryRow(
          userMessageId: retryUserMessageId,
          onRetry: widget.onRetryGeneration!,
        ),
    ];

    final itemCount = widget.messages.length + trailingItems.length;

    final showOlderIndicator = widget.isLoadingOlder || widget.olderPageError;

    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _handleScrollNotification,
          child: ListView.builder(
            key: ConversationDetailKey.scrollable,
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (index < widget.messages.length) {
                final message = widget.messages[index];

                return switch (message.role) {
                  ConversationMessageRole.user => ConversationUserMessageRow(
                    key: ConversationDetailKey.messageRow(message.id),
                    message: message,
                  ),

                  ConversationMessageRole.assistant =>
                    ConversationAssistantMessageRow(
                      key: ConversationDetailKey.messageRow(message.id),
                      message: message,
                      onRendered: () =>
                          widget.onAssistantRendered?.call(message.id),
                      retryUserMessageId:
                          message.status == ConversationMessageStatus.failed
                          ? message.replyToMessageId
                          : null,
                      onRetry:
                          message.status == ConversationMessageStatus.failed &&
                              message.replyToMessageId != null &&
                              widget.onRetryGeneration != null
                          ? widget.onRetryGeneration
                          : null,
                    ),
                };
              }

              final trailingIndex = index - widget.messages.length;

              return trailingItems[trailingIndex];
            },
          ),
        ),

        if (showOlderIndicator)
          Positioned(
            top: 0,
            right: 16.w,
            left: 16.w,
            child: ConversationOlderPageIndicator(
              isLoading: widget.isLoadingOlder,
              hasError: widget.olderPageError,
              onRetry: widget.onOlderMessagesRequested,
            ),
          ),
      ],
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null &&
        notification.metrics.extentBefore <= _topThreshold &&
        widget.hasOlderMessages &&
        !widget.isLoadingOlder) {
      widget.onOlderMessagesRequested();
    }
    return false;
  }

  bool _hasPrependedMessages(ConversationMessageList oldWidget) {
    if (widget.messages.length <= oldWidget.messages.length ||
        oldWidget.messages.isEmpty ||
        widget.messages.isEmpty) {
      return false;
    }
    return widget.messages.first.id != oldWidget.messages.first.id;
  }
}
