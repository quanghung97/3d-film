import 'package:flutter/material.dart';

/// Notification-center route showing the user's Ask letters as sealed replies.
///
/// Currently disabled: `AskLetterListBloc` was removed, so the body below is
/// commented out and the route renders nothing. `NotificationAskTurnCard` is
/// still live and covered by
/// `test/presentation/notification/widgets/notification_ask_turn_card_test.dart`,
/// so restoring this screen means rebuilding the list bloc, not the card.
// TODO(notification): rebuild the list bloc and re-enable the body.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox();

    //   final l10n = AppLocalizations.of(context)!;

    //   return BlocListener<AskLetterListBloc, AskLetterListState>(
    //     key: NotificationKey.screen,
    //     listenWhen: (previous, current) =>
    //         previous.error != current.error &&
    //         current.status.isFailure &&
    //         current.error != null,
    //     listener: (context, state) {
    //       AppToast.show(
    //         message: state.error!.displayError(l10n),
    //         type: AppToastType.error,
    //       );
    //     },
    //     child: Scaffold(
    //       body: Stack(
    //         fit: StackFit.expand,
    //         children: [
    //           Assets.images.notificationNoticeBoardBackground.image(
    //             fit: BoxFit.cover,
    //             excludeFromSemantics: true,
    //           ),
    //           SafeArea(
    //             child: Column(
    //               children: [
    //                 //* Notification Header Section: back navigation above the notice board.
    //                 SizedBox(
    //                   height: 128.h,
    //                   child: Align(
    //                     alignment: Alignment.topLeft,
    //                     child: Padding(
    //                       padding: EdgeInsets.only(left: 20.w, top: 16.h),
    //                       child: Semantics(
    //                         label: l10n.notificationScreenTitle,
    //                         child: const AppBackButton(),
    //                       ),
    //                     ),
    //                   ),
    //                 ),
    //                 //* Notification Letters Section: Ask turns in their notification-card variant.
    //                 Expanded(
    //                   child: NotificationTurnList(
    //                     onOpenTurn: _openTurn,
    //                     onRefresh: () => _refresh(context),
    //                     onLoadMore: () => context.read<AskLetterListBloc>().add(
    //                       const AskLetterListEvent.loadMoreRequested(),
    //                     ),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ],
    //       ),
    //     ),
    //   );
    // }

    // Future<void> _refresh(BuildContext context) async {
    //   final bloc = context.read<AskLetterListBloc>();
    //   final completed = bloc.stream.firstWhere(
    //     (state) => !state.status.isLoading,
    //   );
    //   bloc.add(const AskLetterListEvent.refreshed());
    //   await completed;
    // }

    // void _openTurn(String _) {
    //   // TODO(ask-realtime): Open the conversation detail when it is available.
  }
}
