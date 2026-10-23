import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_body.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_header.dart';

/// Route-level composition for the user's Conversation list.
class ConversationListScreen extends StatefulWidget {
  const ConversationListScreen({this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  State<ConversationListScreen> createState() => _ConversationListScreenState();
}

class _ConversationListScreenState extends State<ConversationListScreen> {
  late final _actions = _ConversationListActions(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = _actions;

    return BlocListener<ConversationListBloc, ConversationListState>(
      key: ConversationListKey.screen,
      listenWhen: (previous, current) =>
          previous.error != current.error && current.error != null,
      listener: (context, state) {
        AppToast.show(
          message: state.error!.displayMessage(l10n),
          type: AppToastType.error,
        );
      },
      child: Scaffold(
        backgroundColor: context.appColors.bg.scaffold,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Assets.images.conversationBackground.image(
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: Column(
                children: [
                  //* History Header Section: localized title and back, without compose.
                  ConversationListHeader(
                    onBack: widget.onBack ?? () => context.pop(),
                  ),
                  //* Conversation List Section: preserve load, empty, and paging states.
                  Expanded(
                    child: ConversationListBody(
                      onQuestionSelected: actions.askQuestion,
                      onOpenConversation: actions.openConversation,
                      onRefresh: actions.refresh,
                      onLoadMore: actions.loadMore,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationListActions {
  _ConversationListActions(this._context);

  final BuildContext _context;
  bool _isOpeningQuestion = false;

  Future<void> askQuestion(String question) async {
    if (_isOpeningQuestion || !(ModalRoute.isCurrentOf(_context) ?? true)) {
      return;
    }
    _isOpeningQuestion = true;
    final bloc = _context.read<ConversationListBloc>();
    await _context.push<void>(
      Routes.conversationDraft,
      extra: ConversationDraftArgs(question: question, submitImmediately: true),
    );
    _isOpeningQuestion = false;
    if (!bloc.isClosed) {
      bloc.add(const ConversationListEvent.refreshed());
    }
  }

  void loadMore() {
    _context.read<ConversationListBloc>().add(
      const ConversationListEvent.loadMoreRequested(),
    );
  }

  Future<void> openConversation(String conversationId) async {
    final bloc = _context.read<ConversationListBloc>();
    await _context.push<void>(Routes.conversationDetailPath(conversationId));
    if (!bloc.isClosed) {
      bloc.add(const ConversationListEvent.refreshed());
    }
  }

  Future<void> refresh() async {
    final bloc = _context.read<ConversationListBloc>();
    final completion = Completer<void>();
    bloc.add(ConversationListEvent.refreshed(completion: completion));
    await completion.future;
  }
}
