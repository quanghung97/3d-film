import 'dart:async';
import 'package:astara/presentation/nav_conversation/conversation_ask/widgets/conversation_ask_payment_gate.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/toast/app_toast_type.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/conversation_ask_page.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/cubit/conversation_ask_cubit.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_arrival.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_location_permission.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_ask_header.dart';

/// Owns Ask's controller for the lifetime of its mounted Home tab.
class ConversationAskScreen extends StatelessWidget {
  const ConversationAskScreen({
    required this.createCubit,
    required this.isActive,
    this.onBack,
    super.key,
  });

  final ConversationAskCubit Function() createCubit;
  final bool isActive;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createCubit(),
    child: _ConversationAskBody(isActive: isActive, onBack: onBack),
  );
}

class _ConversationAskBody extends StatefulWidget {
  const _ConversationAskBody({required this.isActive, this.onBack});

  final bool isActive;
  final VoidCallback? onBack;

  @override
  State<_ConversationAskBody> createState() => _ConversationAskBodyState();
}

class _ConversationAskBodyState extends State<_ConversationAskBody>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int _activation = 0;
  bool _wasCurrent = false;
  bool _openingDraft = false;

  bool get _isCurrent =>
      mounted &&
      widget.isActive &&
      (ModalRoute.of(context)?.isCurrent ?? true) &&
      context.read<ConversationAskCubit>().isCurrent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (current && !_wasCurrent && widget.isActive) _scheduleEntry();
    _wasCurrent = current;
  }

  @override
  void didUpdateWidget(covariant _ConversationAskBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      ++_activation;
      if (widget.isActive) _scheduleEntry();
    }
  }

  void _scheduleEntry() {
    final activation = _activation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isCurrent || activation != _activation) return;
      final auth = context.read<AuthBloc>();
      if (auth.state.paymentState == null &&
          !auth.state.isRefreshingEntitlement &&
          auth.state.entitlementRefreshError == null) {
        auth.add(const AuthEvent.entitlementRefreshRequested());
      }
      unawaited(
        context.read<ConversationAskCubit>().entered(
          canPrompt: () => _isCurrent && activation == _activation,
        ),
      );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isCurrent) _refresh();
  }

  void _refresh() {
    if (!_isCurrent) return;
    final cubit = context.read<ConversationAskCubit>();
    unawaited(cubit.refreshUnread());
    unawaited(cubit.refreshPermission());
  }

  Future<void> _open(String location, {Object? extra}) async {
    if (!_isCurrent) return;
    await context.push<void>(location, extra: extra);
  }

  Future<void> _openHistory() =>
      _open(Routes.conversationHistory, extra: ConversationListArrival());

  bool _submit(String question) {
    final text = question.trim();
    if (!_isCurrent || _openingDraft) return false;
    final state = context.read<ConversationAskCubit>().state;
    if (text.isEmpty ||
        state.isRequestingLocation ||
        state.permission?.isGranted != true) {
      return false;
    }
    final quota = context
        .read<AuthBloc>()
        .state
        .paymentState
        ?.conversationQuota;
    final payment = context.read<AuthBloc>().state.paymentState;
    if (payment == null) return false;
    if (!payment.isPro && quota?.remaining == 0) {
      unawaited(_open(Routes.paywall));
      return false;
    }
    if (quota != null && quota.limit > 0 && quota.remaining == 0) {
      AppToast.show(
        message: AppLocalizations.of(context)!.conversationAskQuotaExhausted,
        type: AppToastType.error,
        messageKey: ConversationComposeKey.askQuotaToast,
      );
      return false;
    }
    _openingDraft = true;
    unawaited(
      _open(
        Routes.conversationDraft,
        extra: ConversationDraftArgs(question: text, submitImmediately: true),
      ).whenComplete(() => _openingDraft = false),
    );
    return true;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, auth) {
        if (auth.paymentState == null) {
          return SafeArea(
            top: widget.onBack != null,
            bottom: false,
            child: Column(
              children: [
                ConversationAskHeader(
                  onBack: widget.onBack,
                  onHistory: _openHistory,
                  hasUnreadReply: context.select(
                    (ConversationAskCubit cubit) => cubit.state.hasUnreadReply,
                  ),
                ),
                Expanded(
                  child: ConversationAskPaymentGate(
                    failed:
                        !auth.isRefreshingEntitlement &&
                        auth.entitlementRefreshError != null,
                    onRetry: () => context.read<AuthBloc>().add(
                      const AuthEvent.entitlementRefreshRequested(),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return BlocBuilder<ConversationAskCubit, ConversationAskState>(
          buildWhen: (previous, current) =>
              previous.hasUnreadReply != current.hasUnreadReply ||
              previous.permission != current.permission ||
              previous.isRequestingLocation != current.isRequestingLocation,
          builder: (context, state) => ConversationAskPage(
            hasUnreadReply: state.hasUnreadReply,
            canAsk:
                state.permission?.isGranted == true &&
                !state.isRequestingLocation,
            permissionGate: ConversationLocationPermission(
              permission: state.permission,
              isRequesting: state.isRequestingLocation,
              onPressed: () {
                if (!_isCurrent) return;
                final cubit = context.read<ConversationAskCubit>();
                unawaited(
                  cubit.state.permission?.requiresSettingsRedirect == true
                      ? cubit.openSettings()
                      : cubit.requestPermission(retry: true),
                );
              },
            ),
            onQuestionSubmitted: _submit,
            onBack: widget.onBack,
            onHistory: _openHistory,
            onSuggestions: () => unawaited(_open(Routes.conversationQuestions)),
          ),
        );
      },
    );
  }
}
