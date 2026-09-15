import 'package:flutter/material.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/conversation_compose/widgets/conversation_compose_body.dart';
import 'package:lifelight/presentation/conversation_compose/widgets/conversation_compose_input_bar.dart';

/// Route-level composition for a new Conversation message.
class ConversationComposeScreen extends StatefulWidget {
  const ConversationComposeScreen({super.key});

  @override
  State<ConversationComposeScreen> createState() =>
      _ConversationComposeScreenState();
}

class _ConversationComposeScreenState extends State<ConversationComposeScreen> {
  final _questionController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: ConversationComposeKey.screen,
      body: const ConversationComposeBody(),
      bottomNavigationBar: ConversationComposeInputBar(
        controller: _questionController,
        placeholder: l10n.conversationComposePlaceholder,
      ),
    );
  }
}
