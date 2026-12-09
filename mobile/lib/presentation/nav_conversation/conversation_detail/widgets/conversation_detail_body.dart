import 'package:astara/common/widgets/app_bar_wrapper.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/widgets/conversation_ask_history_action.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_arrival.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_night_backdrop.dart';
import 'package:astara/app/router/routes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/common/widgets/ask_priest_app_bar.dart';
import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/constants/app_constants.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/domain/conversation/entities/conversation_message.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_empty_state.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_connection_banner.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_detail_error_state.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_message_list.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_input_bar.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_transit_card.dart';

/// Background, header, and transcript for a populated Conversation route.
class ConversationDetailBody extends StatelessWidget {
  /// Creates the detail shell.
  const ConversationDetailBody({
    required this.state,
    required this.scrollController,
    required this.onOlderMessagesRequested,
    required this.onRetry,
    required this.onRetryGeneration,
    required this.onRetryPendingUserMessage,
    required this.showJumpToLatest,
    required this.onJumpToLatest,
    this.onAssistantRendered,
    this.emptyState,
    this.permissionGate,
    this.showFilmGuide = false,
    super.key,
  });

  /// State supplied by the route-owned BLoC.
  final ConversationDetailState state;

  /// Transcript controller owned by the route screen.
  final ScrollController scrollController;

  /// Requests another older page.
  final VoidCallback onOlderMessagesRequested;

  /// Retries the initial detail request.
  final VoidCallback onRetry;

  /// Re-runs the failed generation for an unanswered user message.
  final ValueChanged<String> onRetryGeneration;

  /// Retries the optimistic POST after its delivery fails.
  final VoidCallback onRetryPendingUserMessage;

  /// Visibility of the jump-to-latest action, watched by that button alone.
  final ValueListenable<bool> showJumpToLatest;

  /// Scrolls to the newest message.
  final VoidCallback onJumpToLatest;
  final ValueChanged<String>? onAssistantRendered;

  /// Optional route-owned content for an unsent, non-transit draft.
  final Widget? emptyState;

  /// Location consent UI supplied by the route without hiding its app bar.
  final Widget? permissionGate;
  final bool showFilmGuide;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (showFilmGuide)
          const ConversationNightBackdrop()
        else if (permissionGate == null)
          Positioned.fill(
            child: Assets.images.transitOrbit.backgroundMoon.image(
              fit: BoxFit.fitHeight,
            ),
          ),
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: showFilmGuide
                    ? AppBarWrapper(
                        title: '',
                        backButtonKey: AppBarWrapperKey.backButton,
                        padding: EdgeInsets.symmetric(vertical: context.h(12)),
                        onBack: () => context.pop(),
                        trailing: ConversationAskHistoryAction(
                          hasUnreadReply: false,
                          onPressed: () => context.push<void>(
                            Routes.conversationHistory,
                            extra: ConversationListArrival(),
                          ),
                        ),
                      )
                    : AskPriestAppBar(onBack: () => context.pop()),
              ),
              //* Transit Section: the Home transit the conversation was
              //* asked from.
              if (state.conversation?.transit ?? state.transit
                  case final transit? when !showFilmGuide)
                Padding(
                  // The transcript below starts with its own 12px inset.
                  padding: EdgeInsets.fromLTRB(16.r, 12.r, 16.r, 0),
                  child: ConversationTransitCard(transit: transit),
                ),
              Expanded(
                child: _ConversationDetailContent(
                  state: state,
                  emptyState: emptyState,
                  showFilmGuide: showFilmGuide,
                  permissionGate: permissionGate,
                  scrollController: scrollController,
                  onOlderMessagesRequested: onOlderMessagesRequested,
                  onRetry: onRetry,
                  onRetryGeneration: onRetryGeneration,
                  onRetryPendingUserMessage: onRetryPendingUserMessage,
                  showJumpToLatest: showJumpToLatest,
                  onJumpToLatest: onJumpToLatest,
                  onAssistantRendered: onAssistantRendered,
                ),
              ),
              if (permissionGate == null) ...[
                AppConstants.intputBarHeight.verticalSpace,
                // The composer grows by the quote it carries.
                if (state.draftQuote != null)
                  SizedBox(
                    height: ConversationComposeInputBar.quoteHeaderExtent,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ConversationDetailContent extends StatelessWidget {
  const _ConversationDetailContent({
    required this.state,
    required this.scrollController,
    required this.onOlderMessagesRequested,
    required this.onRetry,
    required this.onRetryGeneration,
    required this.onRetryPendingUserMessage,
    required this.showJumpToLatest,
    required this.onJumpToLatest,
    this.onAssistantRendered,
    this.emptyState,
    this.permissionGate,
    this.showFilmGuide = false,
  });

  final ConversationDetailState state;
  final ScrollController scrollController;
  final VoidCallback onOlderMessagesRequested;
  final VoidCallback onRetry;
  final ValueChanged<String> onRetryGeneration;
  final VoidCallback onRetryPendingUserMessage;
  final ValueListenable<bool> showJumpToLatest;
  final VoidCallback onJumpToLatest;
  final ValueChanged<String>? onAssistantRendered;

  /// Optional route-owned content for an unsent, non-transit draft.
  final Widget? emptyState;

  /// Location consent UI supplied by the route without hiding its app bar.
  final Widget? permissionGate;
  final bool showFilmGuide;

  @override
  Widget build(BuildContext context) {
    if (permissionGate != null) return permissionGate!;
    if (showFilmGuide && emptyState != null) return emptyState!;
    if (state.conversation == null &&
        state.acceptedSeed == null &&
        state.pendingUserMessage == null) {
      // An unsent draft has nothing to load: invite the first question
      // instead — unless it is asked from a transit, whose card says enough.
      if (state.isDraft && state.transit != null) {
        return const SizedBox.shrink();
      }
      if (state.isDraft) {
        if (emptyState != null) return emptyState!;
        final l10n = AppLocalizations.of(context)!;
        return Container(
          alignment: Alignment.center,
          child: ConversationComposeEmptyState(
            illustration: Assets.images.conversationComposeEmpty.image(
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            description: l10n.conversationComposeDescription,
          ),
        );
      }
      if (state.status.isFailure) {
        return ConversationDetailErrorState(onRetry: onRetry);
      }
      return const Center(child: AppCircularProgress(size: 28));
    }

    final messages = state.conversation?.messages.messages ?? const [];
    final retryableUserMessageId = state.retryableUserMessage?.id;
    final failedAssistantUserMessageId = messages.reversed
        .where(
          (message) =>
              message.role == ConversationMessageRole.assistant &&
              message.status == ConversationMessageStatus.failed,
        )
        .map((message) => message.replyToMessageId)
        .nonNulls
        .firstOrNull;
    final generationRetryUserMessageId =
        retryableUserMessageId ?? failedAssistantUserMessageId;

    return Column(
      children: [
        ConversationConnectionBanner(state: state),
        Expanded(
          child: Stack(
            children: [
              ConversationMessageList(
                messages: messages,
                onAssistantRendered: onAssistantRendered,
                acceptedSeed: state.acceptedSeed,
                retryableUserMessageId: retryableUserMessageId,
                onRetryGeneration: generationRetryUserMessageId == null
                    ? null
                    : () => onRetryGeneration(generationRetryUserMessageId),
                scrollController: scrollController,
                hasOlderMessages: state.hasOlderMessages,
                isLoadingOlder: state.isLoadingOlder,
                olderPageError: state.olderPageError != null,
                onOlderMessagesRequested: onOlderMessagesRequested,
                pendingUserMessage: state.pendingUserMessage,
                pendingUserMessageFailed:
                    state.pendingUserMessage != null &&
                    !state.isSubmitting &&
                    state.nonBlockingError != null,
                onRetryPendingUserMessage: onRetryPendingUserMessage,
              ),
              Positioned(
                right: 16.w,
                bottom: 12.h + AppConstants.intputBarHeight.h,
                child: ValueListenableBuilder<bool>(
                  valueListenable: showJumpToLatest,
                  builder: (context, visible, child) =>
                      visible ? child! : const SizedBox.shrink(),
                  child: _JumpToLatestButton(onPressed: onJumpToLatest),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _JumpToLatestButton extends StatelessWidget {
  const _JumpToLatestButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.conversationDetailJumpToLatest,
      child: Material(
        color: context.appColors.action.primary,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          key: ConversationDetailKey.jumpToLatest,
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 18.r,
                  color: context.appColors.text.onPrimary,
                ),
                SizedBox(width: 4.w),
                Text(
                  l10n.conversationDetailJumpToLatest,
                  style: context.textTheme.body.text5Intrinsic.copyWith(
                    color: context.appColors.text.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
