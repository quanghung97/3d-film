import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';

class AskThePriestScreen extends StatelessWidget {
  const AskThePriestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: AskPriestKey.screen,
      body: SafeArea(
        child: AppBarWrapper(
          title: l10n.askPriestTitle,
          description: l10n.askPriestRemainingToday,
        ),
      ),
    );
  }
}
