import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/ask_letter_list/keys/ask_letter_list_key.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/inbox_header_section.dart';
import 'package:lifelight/presentation/ask_letter_list/widgets/inbox_letters_section.dart';

class AskLetterListScreen extends StatelessWidget {
  const AskLetterListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AskLetterListBloc, AskLetterListState>(
      listenWhen: (previous, current) =>
          previous.error != current.error &&
          current.status.isFailure &&
          current.error != null,
      listener: (context, state) {
        AppToast.show(
          message: state.error!.displayError(l10n),
          type: AppToastType.error,
          messageKey: AskLetterListKey.errorMessage,
        );
      },
      child: _AskLetterListLayout(actions: _AskLetterListActions(context)),
    );
  }
}

class _AskLetterListLayout extends StatelessWidget {
  const _AskLetterListLayout({required this.actions});

  final _AskLetterListActions actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: AskLetterListKey.screen,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Assets.images.imageOnboardingBackground.image(fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                //* Inbox Header Section: title, subtitle, and compose affordance.
                InboxHeaderSection(onCompose: actions.compose),
                //* Letter Groups Section: loading, inbox content, and pagination.
                Expanded(
                  child: InboxLettersSection(
                    onOpenTurn: actions.openTurn,
                    onRefresh: actions.refresh,
                    onLoadMore: actions.loadMore,
                  ),
                ),
                AppBottomNav(selectedIndex: AppBottomNavDestination.ask.index),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AskLetterListActions {
  const _AskLetterListActions(this._context);

  final BuildContext _context;

  Future<void> compose() async {
    final submitted = await _context.push<bool>(Routes.askPriest);
    if (submitted == true && _context.mounted) _refresh();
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

  Future<void> openTurn(String turnId) async {
    final opened = await _context.push<bool>(Routes.askReadReplyFor(turnId));
    if (opened == true && _context.mounted) _refresh();
  }

  void _refresh() {
    _context.read<AskLetterListBloc>().add(
      const AskLetterListEvent.refreshed(),
    );
  }
}
