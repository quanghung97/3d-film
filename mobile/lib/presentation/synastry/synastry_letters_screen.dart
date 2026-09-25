import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_letters_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_letters_body.dart';

/// S-10-02: the Synastry letters inbox. Lists turns that already have a
/// result (sealed/opened/locked); S-10-01/F-05 owns pending turns.
class SynastryLettersScreen extends StatelessWidget {
  const SynastryLettersScreen({super.key});

  void _onOpenLetter(BuildContext context, SynastryTurn turn) {
    final lettersState = context.read<SynastryLettersBloc>().state;
    final partnerName = lettersState.partnerNameFor(turn.profileId);

    switch (turn.status) {
      case SynastryTurnStatus.answeredSealed:
        context.push(
          Routes.synastryResultPath(turn.id),
          extra: SynastrySealedEnvelopeArgs(
            relationshipIntent: turn.relationshipIntent,
            partnerName: partnerName,
          ),
        );
      case SynastryTurnStatus.answeredOpened:
      case SynastryTurnStatus.answeredLocked:
        context.push(
          Routes.synastryReading,
          extra: SynastryReadingArgs(turn: turn, partnerName: partnerName),
        );
      case SynastryTurnStatus.pending:
      case SynastryTurnStatus.failed:
        // These statuses are not rendered by the letters inbox.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppScaffold(
      key: SynastryKey.letters,
      title: l10n.synastryLettersScreenTitle,
      body: SynastryLettersBody(
        onOpenLetter: (turn) => _onOpenLetter(context, turn),
      ),
    );
  }
}
