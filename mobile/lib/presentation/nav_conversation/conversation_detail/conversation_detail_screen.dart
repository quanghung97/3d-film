import 'dart:async';

import 'package:astara/app/router/routes.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_ask_guide.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_night_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_visibility.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/widgets/entitlement_gate.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/toast/app_toast_type.dart';
import 'package:astara/domain/location/entities/location_permission_state.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_location_permission.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/conversation/entities/conversation_message.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_input_bar.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/widgets/conversation_suggested_questions.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/widgets/conversation_transcript.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';

/// Route-level composition for a Conversation detail or draft.
class ConversationDetailScreen extends StatefulWidget {
  /// Creates the detail screen.
  const ConversationDetailScreen({
    this.initialMessage,
    this.autoSubmitInitialMessage = false,
    this.isDraft = false,
    this.fromFilm = false,
    super.key,
  });

  /// Prefilled text for the composer. Null opens it empty; when
  /// [autoSubmitInitialMessage] is true, this text is sent once the draft is
  /// ready.
  final String? initialMessage;

  /// Whether to submit [initialMessage] once the draft, entitlement and
  /// foreground-location permission are ready.
  final bool autoSubmitInitialMessage;

  /// Whether this route is a new draft with no server-side Conversation yet.
  final bool isDraft;

  final bool fromFilm;

  @override
  State<ConversationDetailScreen> createState() =>
      _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen>
    with WidgetsBindingObserver {
  late final _messageController = TextEditingController(
    text: widget.initialMessage,
  );
  AppFailure? _lastToastedError;
  // Router refreshes can rebuild this route without its original extras.
  late final _fromFilm = widget.fromFilm;
  late final _hasEditablePrefill =
      !_autoSubmitInitialMessage &&
      widget.initialMessage?.trim().isNotEmpty == true;
  late final _autoSubmitInitialMessage = widget.autoSubmitInitialMessage;
  var _autoSubmitScheduled = false;
  var _autoSubmitCompleted = false;

  /// Assistant message whose completion already refreshed the list. SSE can
  /// redeliver a terminal frame, and that must not spend another request.
  String? _listRefreshedForAssistantId;
  final _scrollController = ScrollController();
  ConversationDetailVisibility? _visibility;
  ModalRoute<dynamic>? _detailRoute;
  ModalRoute<dynamic>? _rootRoute;
  bool _active = true;
  final _rendered = <String, Set<String>>{};
  final _acknowledged = <String>{};

  bool get _isVisible =>
      mounted &&
      _active &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
      (_detailRoute?.isCurrent ?? true) &&
      (_rootRoute?.isCurrent ?? true) &&
      !context.read<AuthBloc>().isEndingSession &&
      context.read<AuthBloc>().state.user != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _detailRoute = ModalRoute.of(context);
    ModalRoute.isCurrentOf(context);
    _rootRoute = ConversationRootRouteScope.maybeOf(context)?.route;
    final visibility = ConversationDetailVisibilityScope.maybeOf(context);
    if (_visibility != visibility) _visibility?.unregister(this);
    _visibility = visibility;
    _visibility?.register(this, () => _isVisible);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isVisible) unawaited(_acknowledgeRendered());
    });
  }

  @override
  void deactivate() {
    _active = false;
    _visibility?.unregister(this);
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _active = true;
    _visibility?.register(this, () => _isVisible);
  }

  void _onRendered(String conversationId, String assistantId) {
    _rendered.putIfAbsent(conversationId, () => <String>{}).add(assistantId);
    if (_isVisible) unawaited(_acknowledgeRendered());
  }

  Future<void> _acknowledgeRendered() async {
    if (!_isVisible) return;
    final bloc = context.read<ConversationDetailBloc>();
    final auth = context.read<AuthBloc>();
    final owner = auth.state.user?.id;
    if (owner == null) return;
    final conversationId = bloc.state.conversationId;
    if (conversationId == null) return;
    for (final assistantId in List.of(
      _rendered[conversationId] ?? <String>{},
    )) {
      final key = '$conversationId:$assistantId';
      if (_acknowledged.contains(key) || !_isVisible) continue;
      final success = await bloc.acknowledgeRendered(
        conversationId,
        assistantId,
      );
      if (!mounted || !_active || auth.state.user?.id != owner || !success) {
        continue;
      }
      _acknowledged.add(key);
      final detail = bloc.state.conversation;
      if (detail == null ||
          detail.id != conversationId ||
          detail.messages.messages.lastOrNull?.id != assistantId) {
        continue;
      }
      context.read<ConversationListBloc>().add(
        ConversationListEvent.summaryUpdated(
          ConversationSummary(
            id: detail.id,
            title: detail.title,
            latestMessagePreview: detail.messages.messages.last.content,
            latestGenerationStatus: ConversationGenerationStatus.completed,
            hasUnreadReply: false,
            lastMessageAt: detail.lastMessageAt,
            createdAt: detail.createdAt,
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Asking after the first frame keeps the OS prompt off the route
    // transition, where iOS can drop it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ConversationDetailBloc>().add(
        const ConversationDetailEvent.locationPermissionRequested(),
      );
    });
  }

  @override
  void dispose() {
    _active = false;
    _visibility?.unregister(this);
    WidgetsBinding.instance.removeObserver(this);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    context.read<ConversationDetailBloc>().add(
      ConversationDetailEvent.appLifecycleChanged(state),
    );
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_isVisible) unawaited(_acknowledgeRendered());
      });
    }
  }

  /// Newest assistant message that just settled, used to de-duplicate the
  /// list refresh across redelivered frames and rebuilds.
  String? _terminalAssistantId(ConversationDetailState state) {
    if (state.isRefreshing || state.acceptedSeed != null) return null;
    final messages = state.conversation?.messages.messages;
    if (messages == null || messages.isEmpty) return null;
    final latest = messages.last;
    if (latest.status.isActive) return null;
    if (latest.role == ConversationMessageRole.user) {
      return 'unanswered:${latest.id}';
    }
    return '${latest.id}:${latest.latestEventSequence}:${latest.status.name}';
  }

  void _applyAcceptedSummary(
    BuildContext context,
    ConversationDetailState state,
  ) {
    final seed = state.acceptedSeed;
    if (seed == null) return;
    final list = context.read<ConversationListBloc>();
    final existing = list.state.conversations
        .where((summary) => summary.id == seed.conversationId)
        .firstOrNull;
    final detail = state.conversation;
    final now = DateTime.now().toUtc();
    list.add(
      ConversationListEvent.summaryUpdated(
        ConversationSummary(
          id: seed.conversationId,
          title: existing?.title ?? detail?.title ?? seed.userMessage,
          latestMessagePreview: seed.userMessage,
          latestGenerationStatus: seed.generationStatus,
          hasUnreadReply: false,
          lastMessageAt: now,
          createdAt: existing?.createdAt ?? detail?.createdAt ?? now,
        ),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submitInitialMessageWhenReady(BuildContext context) {
    final bloc = context.read<ConversationDetailBloc>();
    final state = bloc.state;
    final auth = context.read<AuthBloc>().state;
    if (!_autoSubmitInitialMessage ||
        _autoSubmitScheduled ||
        _autoSubmitCompleted ||
        !state.isDraft ||
        !state.canSubmit ||
        !state.hasLocationPermission ||
        state.isRefreshing ||
        auth.paymentState == null ||
        auth.isRefreshingEntitlement ||
        _messageController.text.trim().isEmpty) {
      return;
    }

    _autoSubmitScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoSubmitScheduled = false;
      if (!mounted || _autoSubmitCompleted) return;

      final current = bloc.state;
      final currentAuth = context.read<AuthBloc>().state;
      if (!current.isDraft ||
          !current.canSubmit ||
          !current.hasLocationPermission ||
          current.isRefreshing ||
          currentAuth.paymentState == null ||
          currentAuth.isRefreshingEntitlement) {
        return;
      }

      final message = _messageController.text;
      if (message.trim().isEmpty) return;
      _autoSubmitCompleted = true;
      _messageController.clear();
      bloc.add(ConversationDetailEvent.messageSubmitted(message));
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocListener(
      listeners: [
        BlocListener<ConversationDetailBloc, ConversationDetailState>(
          listenWhen: (previous, current) =>
              current.acceptedSeed != null &&
              previous.acceptedSeed != current.acceptedSeed,
          listener: _applyAcceptedSummary,
        ),
        BlocListener<ConversationDetailBloc, ConversationDetailState>(
          listenWhen: (previous, current) =>
              previous.isDraft != current.isDraft ||
              previous.hasLocationPermission != current.hasLocationPermission,
          listener: (context, _) => _submitInitialMessageWhenReady(context),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              current.paymentState != null &&
              !current.isRefreshingEntitlement &&
              (previous.paymentState == null ||
                  previous.isRefreshingEntitlement),
          listener: (context, _) => _submitInitialMessageWhenReady(context),
        ),
        BlocListener<ConversationDetailBloc, ConversationDetailState>(
          listenWhen: (previous, current) =>
              previous.nonBlockingError != current.nonBlockingError,
          listener: (context, state) {
            final error = state.nonBlockingError;
            if (error == null || error == _lastToastedError) return;
            _lastToastedError = error;
            AppToast.show(
              message: error.displayMessage(l10n),
              type: AppToastType.error,
              messageKey: ConversationDetailKey.sendFailureToast,
            );
          },
        ),
        BlocListener<ConversationDetailBloc, ConversationDetailState>(
          // Every accepted question reserves quota, including follow-ups/retries.
          listenWhen: (previous, current) =>
              current.acceptedSeed != null &&
              previous.acceptedSeed != current.acceptedSeed,
          listener: (context, state) => context.read<AuthBloc>().add(
            const AuthEvent.entitlementRefreshRequested(),
          ),
        ),
        BlocListener<ConversationDetailBloc, ConversationDetailState>(
          // A finished generation changes the list's preview and status, so
          // the row must not stay stale until the user navigates back.
          // Failure counts too: otherwise the list keeps showing "generating"
          // for a reply that will never arrive.
          listenWhen: (previous, current) =>
              previous.hasActiveGeneration &&
              !current.hasActiveGeneration &&
              _terminalAssistantId(current) != null &&
              (current.conversation?.messages.messages.lastOrNull?.role ==
                      ConversationMessageRole.user ||
                  current.conversation?.messages.messages.lastOrNull?.id ==
                      (previous.activeAssistantMessageId ??
                          previous.acceptedSeed?.assistantMessageId)),
          listener: (context, state) {
            final assistantId = _terminalAssistantId(state);
            final detail = state.conversation;
            if (detail != null && assistantId != null) {
              final latest = detail.messages.messages.last;
              final failed =
                  latest.role == ConversationMessageRole.user ||
                  latest.status == ConversationMessageStatus.failed;
              context.read<ConversationListBloc>().add(
                ConversationListEvent.summaryUpdated(
                  ConversationSummary(
                    id: detail.id,
                    title: detail.title,
                    latestMessagePreview: latest.content,
                    latestGenerationStatus: failed
                        ? ConversationGenerationStatus.failed
                        : ConversationGenerationStatus.completed,
                    hasUnreadReply: !failed,
                    lastMessageAt: detail.lastMessageAt,
                    createdAt: detail.createdAt,
                  ),
                ),
              );
            }
            if (assistantId == null ||
                assistantId == _listRefreshedForAssistantId) {
              return;
            }
            _listRefreshedForAssistantId = assistantId;
            // A failed generation refunds its reservation on the server.
            context.read<AuthBloc>().add(
              const AuthEvent.entitlementRefreshRequested(),
            );
            context.read<ConversationListBloc>().add(
              const ConversationListEvent.refreshed(),
            );
          },
        ),
      ],
      child: BlocBuilder<ConversationDetailBloc, ConversationDetailState>(
        buildWhen: (previous, current) =>
            previous.isDraft != current.isDraft ||
            previous.canSubmit != current.canSubmit ||
            previous.hasActiveGeneration != current.hasActiveGeneration ||
            previous.isSubmitting != current.isSubmitting ||
            previous.isRefreshing != current.isRefreshing ||
            previous.conversation != current.conversation ||
            previous.acceptedSeed != current.acceptedSeed ||
            previous.pendingUserMessage != current.pendingUserMessage ||
            previous.draftQuote != current.draftQuote ||
            previous.locationPermission != current.locationPermission ||
            previous.isRequestingLocation != current.isRequestingLocation,
        builder: (context, state) {
          final showFilmGuide =
              (_fromFilm || (_hasEditablePrefill && state.transit != null)) &&
              state.isDraft &&
              state.pendingUserMessage == null &&
              state.acceptedSeed == null;
          final showInlineComposer = showFilmGuide && _hasEditablePrefill;
          final composer = EntitlementGate(
            refreshOnEntry: !widget.isDraft,
            // The composer waits for the conversation on existing chats.
            // Drafts rely on the create endpoint to enforce quota.
            alsoWaitFor:
                widget.isDraft ||
                state.isDraft ||
                state.conversation != null ||
                state.acceptedSeed != null,
            builder: (context, isReady) => ConversationComposeInputBar(
              controller: _messageController,
              guideStyle: showFilmGuide,
              inline: showInlineComposer,
              placeholder: showFilmGuide
                  ? l10n.conversationAskPlaceholder
                  : l10n.conversationComposePlaceholder,
              isSending: state.isSubmitting || state.hasActiveGeneration,
              enabled: !state.isRefreshing && state.hasLocationPermission,
              isLoading: !isReady,
              quote: state.draftQuote,
              onQuoteDismissed: () => context
                  .read<ConversationDetailBloc>()
                  .add(const ConversationDetailEvent.quoteDismissed()),
              onSend: () {
                context.read<ConversationDetailBloc>().add(
                  ConversationDetailEvent.messageSubmitted(
                    _messageController.text,
                  ),
                );
                // Jump to latest message after sending.
                _scrollToBottom();
                return true;
              },
            ),
          );
          final transcript = ConversationTranscript(
            showFilmGuide: showFilmGuide,
            permissionGate: state.hasLocationPermission
                ? null
                : ConversationLocationPermission(
                    permission: state.locationPermission,
                    leading: showInlineComposer ? composer : null,
                    isRequesting: state.isRequestingLocation,
                    onPressed: () => context.read<ConversationDetailBloc>().add(
                      state.locationPermission?.requiresSettingsRedirect == true
                          ? const ConversationDetailEvent.locationSettingsOpened()
                          : const ConversationDetailEvent.locationPermissionRequested(
                              retry: true,
                            ),
                    ),
                  ),
            emptyState: BlocBuilder<AuthBloc, AuthState>(
              buildWhen: (previous, current) =>
                  previous.paymentState != current.paymentState ||
                  previous.isRefreshingEntitlement !=
                      current.isRefreshingEntitlement,
              builder: (context, auth) {
                final onQuestionSelected =
                    (widget.isDraft ||
                            (auth.paymentState != null &&
                                !auth.isRefreshingEntitlement)) &&
                        state.canSubmit &&
                        state.hasLocationPermission &&
                        !state.isRefreshing
                    ? (String question) {
                        final bloc = context.read<ConversationDetailBloc>();
                        if (!bloc.state.isDraft ||
                            !bloc.state.canSubmit ||
                            !bloc.state.hasLocationPermission ||
                            bloc.state.isRefreshing) {
                          return;
                        }
                        _messageController.clear();
                        bloc.add(
                          ConversationDetailEvent.messageSubmitted(question),
                        );
                        _scrollToBottom();
                      }
                    : null;
                return showFilmGuide
                    ? ConversationAskGuide(
                        key: ConversationDetailKey.filmGuide,
                        moreQuestionsKey: ConversationDetailKey.filmGuideMore,
                        questionComposer: showInlineComposer ? composer : null,
                        onQuestionSelected: onQuestionSelected,
                        onMoreQuestions: () =>
                            context.push<void>(Routes.conversationQuestions),
                      )
                    : ConversationSuggestedQuestions(
                        onQuestionSelected: onQuestionSelected,
                      );
              },
            ),
            scrollController: _scrollController,
            onAssistantRendered: _onRendered,
            onOlderMessagesRequested: () => context
                .read<ConversationDetailBloc>()
                .add(const ConversationDetailEvent.olderMessagesRequested()),
            onRetry: () {
              final conversationId = state.conversationId;
              if (conversationId != null) {
                context.read<ConversationDetailBloc>().add(
                  ConversationDetailEvent.started(conversationId),
                );
              }
            },
            onRetryGeneration: (userMessageId) =>
                context.read<ConversationDetailBloc>().add(
                  ConversationDetailEvent.generationRetryRequested(
                    userMessageId,
                  ),
                ),
            onRetryPendingUserMessage: () => context
                .read<ConversationDetailBloc>()
                .add(const ConversationDetailEvent.retryRequested()),
          );
          final keyboard = MediaQuery.viewInsetsOf(context).bottom;
          final bottomInset = keyboard > 0
              ? keyboard
              : MediaQuery.paddingOf(context).bottom;
          return Scaffold(
            key: ConversationDetailKey.screen,
            resizeToAvoidBottomInset: false,
            backgroundColor: showFilmGuide ? Colors.black : null,
            body: showFilmGuide
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      //* Backdrop Section: Stationary night sky behind the draft.
                      const ConversationNightBackdrop(showAskStar: true),
                      Padding(
                        padding: EdgeInsets.only(bottom: keyboard),
                        child: Column(
                          children: [
                            Expanded(child: transcript),
                            if (!showInlineComposer) composer,
                          ],
                        ),
                      ),
                    ],
                  )
                : state.hasLocationPermission
                ? Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.paddingOf(context).bottom,
                        ),
                        child: transcript,
                      ),
                      Positioned(
                        bottom: bottomInset,
                        left: 0,
                        right: 0,
                        child: composer,
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      Positioned.fill(
                        child: Assets.images.transitOrbit.backgroundMoon.image(
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: bottomInset),
                        child: Column(
                          children: [
                            Expanded(child: transcript),
                            composer,
                          ],
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
