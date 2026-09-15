import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_conversation_composer/keys/ask_conversation_composer_key.dart';

class AskConversationComposerScreen extends StatelessWidget {
  const AskConversationComposerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: AskConversationComposerKey.screen,
      body: SafeArea(
        child: AppBarWrapper(
          title: l10n.askPriestTitle,
          description: l10n.askPriestRemainingToday,
        ),
      ),
    );
  }
}
