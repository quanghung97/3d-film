import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/ask_priest_app_bar.dart';
import 'package:lifelight/presentation/ask_conversation_composer/keys/ask_conversation_composer_key.dart';

class AskConversationComposerScreen extends StatelessWidget {
  const AskConversationComposerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: AskConversationComposerKey.screen,
      body: SafeArea(child: AskPriestAppBar()),
    );
  }
}
