import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/presentation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/conversation_detail/widgets/conversation_detail_body.dart';

/// Owns transcript scroll behavior for the Conversation detail route.
///
/// The route screen stays responsible for lifecycle, compose, and BLoC wiring.
/// Follow-latest and jump-to-latest are ephemeral view concerns, so they live
/// here instead of in [ConversationDetailState].
class ConversationTranscript extends StatefulWidget {
  /// Creates the transcript viewport.
  const ConversationTranscript({
    required this.onOlderMessagesRequested,
    required this.onRetry,
    required this.onRetryGeneration,
    super.key,
  });

  /// Requests another older page.
  final VoidCallback onOlderMessagesRequested;

  /// Retries the initial detail request.
  final VoidCallback onRetry;

  /// Re-runs the failed generation for an unanswered user message.
  final ValueChanged<String> onRetryGeneration;

  @override
  State<ConversationTranscript> createState() => _ConversationTranscriptState();
}

class _ConversationTranscriptState extends State<ConversationTranscript> {
  static const _bottomThreshold = 96.0;

  final _scrollController = ScrollController();

  /// Visibility of the jump-to-latest action, watched by that button alone so
  /// a scroll never rebuilds the transcript.
  final _showJumpToLatest = ValueNotifier<bool>(false);

  /// Whether the reader is parked at the newest message. It gates auto-scroll
  /// rather than rendering, so it stays a plain field.
  var _isFollowingLatest = true;

  /// Last transcript this widget reacted to, kept so the listener can compare
  /// against it without mutating state from a `listenWhen` predicate.
  ConversationDetailState? _lastTranscriptState;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _showJumpToLatest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConversationDetailBloc, ConversationDetailState>(
      listenWhen: (previous, current) =>
          previous.conversation != current.conversation ||
          previous.acceptedSeed != current.acceptedSeed,
      listener: _handleTranscriptChanged,
      builder: (context, state) => ConversationDetailBody(
        state: state,
        scrollController: _scrollController,
        onOlderMessagesRequested: widget.onOlderMessagesRequested,
        onRetry: widget.onRetry,
        onRetryGeneration: widget.onRetryGeneration,
        showJumpToLatest: _showJumpToLatest,
        onJumpToLatest: _jumpToLatest,
      ),
    );
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    _isFollowingLatest =
        position.maxScrollExtent - position.pixels <= _bottomThreshold;
    if (_isFollowingLatest) _showJumpToLatest.value = false;
  }

  void _handleTranscriptChanged(
    BuildContext context,
    ConversationDetailState current,
  ) {
    final previous = _lastTranscriptState;
    _lastTranscriptState = current;
    if (previous?.conversation == null && current.conversation != null) {
      _scrollToLatestAfterFrame();
      return;
    }
    if (previous == null) return;
    final previousLast = previous.conversation?.messages.messages.lastOrNull;
    final currentLast = current.conversation?.messages.messages.lastOrNull;
    if (previousLast == null || currentLast == null) return;
    final latestChanged =
        previousLast.id != currentLast.id ||
        previousLast.content != currentLast.content ||
        previousLast.status != currentLast.status;
    if (!latestChanged) return;
    if (_isFollowingLatest) {
      _scrollToLatestAfterFrame();
    } else {
      _showJumpToLatest.value = true;
    }
  }

  void _scrollToLatestAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToLatest(animated: false);
    });
  }

  void _scrollToLatest({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    _isFollowingLatest = true;
    _showJumpToLatest.value = false;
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
