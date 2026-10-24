import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_empty_state.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_content.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_error_state.dart';

/// Selects the loading, empty, and cursor-paginated Conversation list views.
class ConversationListBody extends StatelessWidget {
  const ConversationListBody({
    required this.onOpenConversation,
    required this.onRefresh,
    required this.onLoadMore,
    super.key,
  });

  final ValueChanged<String> onOpenConversation;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<ConversationListBloc, ConversationListState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.conversations != current.conversations ||
          previous.isLoadingMore != current.isLoadingMore ||
          previous.hasNextPage != current.hasNextPage,
      builder: (context, state) {
        if (state.status.isLoading && state.conversations.isEmpty) {
          return const Center(child: AppCircularProgress(size: 28));
        }
        if (state.conversations.isNotEmpty) {
          return ConversationListContent(
            conversations: state.conversations,
            isLoadingMore: state.isLoadingMore,
            canLoadMore:
                state.hasNextPage &&
                !state.status.isLoading &&
                !state.status.isRefreshing,
            onOpenConversation: onOpenConversation,
            onRefresh: onRefresh,
            onLoadMore: onLoadMore,
          );
        }
        Widget? placeholder;
        if (state.status.isSuccess || state.status.isRefreshing) {
          placeholder = LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: ConversationListKey.scrollable,
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConversationListEmptyState(
                    illustration: Assets.images.conversationListEmpty.image(
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    title: l10n.conversationListEmptyTitle,
                    description: l10n.conversationListEmptyDescription,
                  ),
                ),
              ),
            ),
          );
        }
        if (state.status.isFailure) {
          placeholder = LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: ConversationListKey.scrollable,
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: ConversationListErrorState(
                  title: l10n.conversationListErrorTitle,
                  description: l10n.conversationListErrorDescription,
                  retryLabel: l10n.conversationListRetry,
                  onRetry: onRefresh,
                ),
              ),
            ),
          );
        }
        if (placeholder == null) return const SizedBox.shrink();
        return RefreshWrapper(onRefresh: onRefresh, child: placeholder);
      },
    );
  }
}
