import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/conversation_compose/widgets/conversation_compose_input_bar.dart';
import 'package:lifelight/presentation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/conversation_detail/widgets/conversation_detail_body.dart';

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
  static const _bottomThreshold = 96.0;

  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  var _isFollowingLatest = true;
  var _showJumpToLatest = false;
  ConversationDetailState? _previousTranscriptState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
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
      listenWhen: (previous, current) {
        _previousTranscriptState = previous;
        return previous.conversation != current.conversation ||
            previous.acceptedSeed != current.acceptedSeed ||
            previous.nonBlockingError != current.nonBlockingError;
      },
      listener: (context, state) {
        final error = state.nonBlockingError;
        if (error != null &&
            error != _previousTranscriptState?.nonBlockingError) {
          AppToast.show(
            message: error.displayError(l10n),
            type: AppToastType.error,
            messageKey: ConversationDetailKey.sendFailureToast,
          );
        }
        _handleTranscriptChanged(context, state);
      },
      child: BlocBuilder<ConversationDetailBloc, ConversationDetailState>(
        builder: (context, state) => Scaffold(
          key: ConversationDetailKey.screen,
          body: ConversationDetailBody(
            state: state,
            scrollController: _scrollController,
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
            showJumpToLatest: _showJumpToLatest,
            onJumpToLatest: _jumpToLatest,
          ),
          bottomNavigationBar: ConversationComposeInputBar(
            controller: _messageController,
            placeholder: l10n.conversationComposePlaceholder,
            isSending: state.isSubmitting || state.hasActiveGeneration,
            enabled: state.conversation != null || state.acceptedSeed != null,
            onSend: () => context.read<ConversationDetailBloc>().add(
              ConversationDetailEvent.messageSubmitted(_messageController.text),
            ),
          ),
        ),
      ),
    );
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final following =
        position.maxScrollExtent - position.pixels <= _bottomThreshold;
    if (following == _isFollowingLatest && (!following || !_showJumpToLatest)) {
      return;
    }
    setState(() {
      _isFollowingLatest = following;
      if (following) _showJumpToLatest = false;
    });
  }

  void _handleTranscriptChanged(
    BuildContext context,
    ConversationDetailState current,
  ) {
    final previous = _previousTranscriptState;
    _previousTranscriptState = null;
    if (previous == null) return;
    final previousMessages =
        previous.conversation?.messages.messages ?? const [];
    final currentMessages = current.conversation?.messages.messages ?? const [];
    if (previous.conversation == null && current.conversation != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToLatest(animated: false);
      });
      return;
    }
    if (previousMessages.isEmpty || currentMessages.isEmpty) return;
    final previousLast = previousMessages.last;
    final currentLast = currentMessages.last;
    final latestChanged =
        previousLast.id != currentLast.id ||
        previousLast.content != currentLast.content ||
        previousLast.status != currentLast.status;
    if (!latestChanged) return;
    if (_isFollowingLatest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToLatest(animated: false);
      });
    } else if (!_showJumpToLatest) {
      setState(() => _showJumpToLatest = true);
    }
  }

  void _scrollToLatest({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    setState(() {
      _isFollowingLatest = true;
      _showJumpToLatest = false;
    });
    final target = _scrollController.position.maxScrollExtent;
    if (animated) {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  void _jumpToLatest() => _scrollToLatest();
}
