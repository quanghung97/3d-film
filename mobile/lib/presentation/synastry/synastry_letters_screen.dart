import 'package:flutter/material.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_letters_body.dart';

/// S-10-02: the Synastry letters inbox. Lists turns that already have a
/// result (sealed/opened/locked); S-10-01/F-05 owns pending turns.
///
/// Row content is metadata only — opening a letter (F-06) is a later slice.
/// [onOpenLetter] lets that slice wire the tap without this screen knowing
/// its destination; unwired, a tap does nothing.
class SynastryLettersScreen extends StatelessWidget {
  const SynastryLettersScreen({this.onOpenLetter, super.key});

  final ValueChanged<String>? onOpenLetter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      key: SynastryKey.letters,
      title: l10n.synastryLettersScreenTitle,
      body: SynastryLettersBody(onOpenLetter: onOpenLetter ?? (_) {}),
    );
  }
}
