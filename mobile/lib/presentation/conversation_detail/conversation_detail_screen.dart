import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/entitlement_gate.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/conversation_compose/widgets/conversation_compose_input_bar.dart';
import 'package:lifelight/presentation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/conversation_detail/widgets/conversation_transcript.dart';

/// Route-level composition for a populated realtime Conversation.
class ConversationDetailScreen extends StatefulWidget {
  /// Creates the detail screen.
  const ConversationDetailScreen({super.key});

  @override
  State<ConversationDetailScreen> createState() =>
      _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen>
    with WidgetsBindingObserver {
  final _messageController = TextEditingController();
  ApiException? _lastToastedError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    context.read<ConversationDetailBloc>().add(
      ConversationDetailEvent.appLifecycleChanged(state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<ConversationDetailBloc, ConversationDetailState>(
      listenWhen: (previous, current) =>
          previous.nonBlockingError != current.nonBlockingError,
      listener: (context, state) {
        final error = state.nonBlockingError;
        if (error == null || error == _lastToastedError) return;
        _lastToastedError = error;
        AppToast.show(
          message: error.displayError(l10n),
          type: AppToastType.error,
          messageKey: ConversationDetailKey.sendFailureToast,
        );
      },
      child: BlocBuilder<ConversationDetailBloc, ConversationDetailState>(
        builder: (context, state) => Scaffold(
          key: ConversationDetailKey.screen,
          body: ConversationTranscript(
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
          ),
          bottomNavigationBar: EntitlementGate(
            // The composer also needs a thread to send into, so both the quota
            // and the conversation must have landed.
            alsoWaitFor:
                state.conversation != null || state.acceptedSeed != null,
            builder: (context, isReady) => ConversationComposeInputBar(
              controller: _messageController,
              placeholder: l10n.conversationComposePlaceholder,
              isSending: state.isSubmitting || state.hasActiveGeneration,
              isLoading: !isReady,
              onSend: () => context.read<ConversationDetailBloc>().add(
                ConversationDetailEvent.messageSubmitted(
                  _messageController.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
