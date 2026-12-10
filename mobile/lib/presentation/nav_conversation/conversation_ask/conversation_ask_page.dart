import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/widgets/conversation_ask_quota.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_input_bar.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_ask_guide.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_ask_header.dart';
import 'package:flutter/material.dart';

/// Ask tab content. Home owns the backdrop and navigation.
class ConversationAskPage extends StatefulWidget {
  const ConversationAskPage({
    required this.hasUnreadReply,
    required this.canAsk,
    required this.permissionGate,
    required this.onQuestionSubmitted,
    required this.onHistory,
    required this.onSuggestions,
    this.onBack,
    super.key,
  });

  final bool hasUnreadReply;
  final bool canAsk;
  final Widget permissionGate;

  /// Returns whether the question was accepted; only then is the draft cleared.
  final bool Function(String question) onQuestionSubmitted;
  final VoidCallback onHistory;
  final VoidCallback onSuggestions;
  final VoidCallback? onBack;

  @override
  State<ConversationAskPage> createState() => _ConversationAskPageState();
}

class _ConversationAskPageState extends State<ConversationAskPage> {
  final _controller = TextEditingController();

  bool _submit(String question) {
    FocusScope.of(context).unfocus();
    return widget.onQuestionSubmitted(question);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: widget.onBack != null,
      bottom: false,
      child: Column(
        key: ConversationComposeKey.askScreen,
        children: [
          //* Header Section: Back and History stay accessible during location consent.
          ConversationAskHeader(
            onBack: widget.onBack,
            hasUnreadReply: widget.hasUnreadReply,
            onHistory: () {
              FocusScope.of(context).unfocus();
              widget.onHistory();
            },
          ),
          Expanded(
            child: widget.canAsk
                ? ConversationAskGuide(
                    onQuestionSelected: _submit,
                    onMoreQuestions: widget.onSuggestions,
                  )
                : Column(
                    children: [
                      Expanded(child: widget.permissionGate),
                      TextButton(
                        key: ConversationComposeKey.askSuggestions,
                        onPressed: widget.onSuggestions,
                        child: Text(l10n.conversationFilmMoreQuestions),
                      ),
                    ],
                  ),
          ),
          if (widget.canAsk) ...[
            const ConversationAskQuota(),
            //* Composer Section: Reused bottom input and send button.
            ConversationComposeInputBar(
              guideStyle: true,
              fieldKey: ConversationComposeKey.askQuestionField,
              sendKey: ConversationComposeKey.askSend,
              controller: _controller,
              placeholder: l10n.conversationAskPlaceholder,
              onSend: () => _submit(_controller.text),
            ),
          ],
        ],
      ),
    );
  }
}
