import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';

/// A distinct arrival asks the retained list to revalidate without opening it.
final class ConversationListArrival {
  ConversationListArrival();
}

class RefreshConversationListOnArrival extends StatefulWidget {
  const RefreshConversationListOnArrival({
    required this.arrival,
    required this.child,
    super.key,
  });

  final ConversationListArrival? arrival;
  final Widget child;

  @override
  State<RefreshConversationListOnArrival> createState() =>
      _RefreshConversationListOnArrivalState();
}

class _RefreshConversationListOnArrivalState
    extends State<RefreshConversationListOnArrival> {
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void didUpdateWidget(RefreshConversationListOnArrival oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.arrival, widget.arrival)) _refresh();
  }

  void _refresh() {
    if (widget.arrival == null) return;
    context.read<ConversationListBloc>().add(
      const ConversationListEvent.refreshed(),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
