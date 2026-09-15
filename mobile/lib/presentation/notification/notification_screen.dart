import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_letter_list/bloc/ask_letter_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_turn_list.dart';

/// Notification-center route showing the user's Ask letters as sealed replies.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AskLetterListBloc, AskLetterListState>(
      key: NotificationKey.screen,
      listenWhen: (previous, current) =>
          previous.error != current.error &&
          current.status.isFailure &&
          current.error != null,
      listener: (context, state) {
        AppToast.show(
          message: state.error!.displayError(l10n),
          type: AppToastType.error,
        );
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Assets.images.notificationNoticeBoardBackground.image(
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            SafeArea(
              child: Column(
                children: [
                  //* Notification Header Section: back navigation above the notice board.
                  SizedBox(
                    height: 128.h,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 20.w, top: 16.h),
                        child: Semantics(
                          label: l10n.notificationScreenTitle,
                          child: const AppBackButton(),
                        ),
                      ),
                    ),
                  ),
                  //* Notification Letters Section: Ask turns in their notification-card variant.
                  Expanded(
                    child: NotificationTurnList(
                      onOpenTurn: (turnId) => _openTurn(context, turnId),
                      onRefresh: () => _refresh(context),
                      onLoadMore: () => context.read<AskLetterListBloc>().add(
                        const AskLetterListEvent.loadMoreRequested(),
                      ),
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

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<AskLetterListBloc>();
    final completed = bloc.stream.firstWhere(
      (state) => !state.status.isLoading,
    );
    bloc.add(const AskLetterListEvent.refreshed());
    await completed;
  }

  Future<void> _openTurn(BuildContext context, String turnId) async {
    await context.push<void>(Routes.askReadReplyFor(turnId));
  }
}
