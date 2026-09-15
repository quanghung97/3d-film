import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_letter_card_shimmer.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/ask_letter_list_content.dart';

/// Switches between inbox loading, content, and empty states.
class InboxLettersSection extends StatelessWidget {
  const InboxLettersSection({
    required this.onOpenTurn,
    required this.onRefresh,
    required this.onLoadMore,
    super.key,
  });

  final ValueChanged<String> onOpenTurn;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AskLetterListBloc, AskLetterListState>(
      builder: (context, state) {
        if (state.status.isLoading && state.turns.isEmpty) {
          return const _InboxLoadingState();
        }

        if (state.turns.isNotEmpty) {
          return AskLetterListContent(
            turns: state.turns,
            isLoadingMore: state.isLoadingMore,
            canLoadMore: state.hasNextPage && !state.status.isLoading,
            onOpenTurn: onOpenTurn,
            onRefresh: onRefresh,
            onLoadMore: onLoadMore,
          );
        }

        if (state.status.isSuccess) return const _InboxEmptyState();

        return const SizedBox.shrink();
      },
    );
  }
}

class _InboxLoadingState extends StatelessWidget {
  const _InboxLoadingState();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Center(
        child: Column(
          key: AskConversationListKey.shimmer,
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (_) => const AskLetterCardShimmer()),
        ),
      ),
    );
  }
}

class _InboxEmptyState extends StatelessWidget {
  const _InboxEmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Text(
        l10n.askLetterListEmpty,
        key: AskConversationListKey.emptyMessage,
        textAlign: TextAlign.center,
        style: context.textTheme.body.text3.copyWith(
          color: context.appColors.text.base.white,
        ),
      ),
    );
  }
}
