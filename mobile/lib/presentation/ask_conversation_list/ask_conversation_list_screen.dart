import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_conversation_list/keys/ask_conversation_list_key.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/inbox_header_section.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/inbox_letters_section.dart';

class AskConversationListScreen extends StatelessWidget {
  const AskConversationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AskLetterListBloc, AskLetterListState>(
      key: AskConversationListKey.screen,
      listenWhen: (previous, current) =>
          previous.error != current.error &&
          current.status.isFailure &&
          current.error != null,
      listener: (context, state) {
        AppToast.show(
          message: state.error!.displayError(l10n),
          type: AppToastType.error,
          messageKey: AskConversationListKey.errorMessage,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: _AskConversationListLayout(
          actions: _AskConversationListActions(context),
        ),
      ),
    );
  }
}

class _AskConversationListLayout extends StatelessWidget {
  const _AskConversationListLayout({required this.actions});

  final _AskConversationListActions actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        //* Inbox Header Section: title, subtitle, and compose affordance.
        InboxHeaderSection(onCompose: actions.compose),
        //* Conversation List Section: temporary legacy visuals and pagination.
        Expanded(
          child: InboxLettersSection(
            onOpenTurn: actions.openTurn,
            onRefresh: actions.refresh,
            onLoadMore: actions.loadMore,
          ),
        ),
      ],
    );
  }
}

class _AskConversationListActions {
  const _AskConversationListActions(this._context);

  final BuildContext _context;

  Future<void> compose() async {
    await _context.push<bool>(Routes.askConversationComposer);
    if (_context.mounted) _refresh();
  }

  Future<void> refresh() async {
    final bloc = _context.read<AskLetterListBloc>();
    final completed = bloc.stream.firstWhere(
      (state) => !state.status.isLoading,
    );
    bloc.add(const AskLetterListEvent.refreshed());
    await completed;
  }

  void loadMore() {
    _context.read<AskLetterListBloc>().add(
      const AskLetterListEvent.loadMoreRequested(),
    );
  }

  void openTurn(String _) {
    // TODO(ask-realtime): Open the conversation detail when it is available.
  }

  void _refresh() {
    _context.read<AskLetterListBloc>().add(
      const AskLetterListEvent.refreshed(),
    );
  }
}
