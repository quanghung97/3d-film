import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/paywall/entities/paywall_result.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_full.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_locked_state.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_teaser.dart';

/// F-07 (`431:8136` overview / `461:9427` Koota detail): the opened Synastry
/// reading, pushed once F-06's envelope opens it (see [SynastryReadingArgs]
/// and the router wiring in `app_router.dart`).
///
/// Takes the already-opened [turn] directly rather than reading it off
/// `SynastryTurnOpenCubit`: that cubit's whole responsibility is the single
/// "open this turn" command/response round trip for F-06 (see its own doc
/// comment), and this screen has no further command to send it and no
/// loading/error state of its own — coupling it to that cubit would pull in
/// a controller whose lifetime and failure semantics belong to a different
/// screen, for state this screen only needs to read once. [turn] is a plain
/// immutable domain entity, not a DTO, so passing it directly keeps this
/// screen's dependency to exactly the data it renders (mirrors
/// `journalDetail`, which takes its `JournalEntry` the same way because it
/// also never re-fetches).
///
/// [turn.contentAccess] alone decides what renders — never a local guess:
/// `full` shows everything, `teaser` shows only the already-truncated
/// narrative plus the sell block, and anything else (`locked`, or the
/// theoretically-unreachable `sealed`/null after an open) shows no reading
/// content at all.
class SynastryReadingScreen extends StatefulWidget {
  const SynastryReadingScreen({
    required this.turn,
    this.partnerName,
    super.key,
  });

  final SynastryTurn turn;

  /// The saved partner's name, already resolved upstream (letters inbox /
  /// F-06), or null when it could not be resolved.
  final String? partnerName;

  @override
  State<SynastryReadingScreen> createState() => _SynastryReadingScreenState();
}

class _SynastryReadingScreenState extends State<SynastryReadingScreen> {
  int _tabIndex = 0;

  Future<void> _handleUpgrade(BuildContext context) async {
    final result = await context.push<PaywallResult>(Routes.paywall);
    final verified = result?.verified ?? false;
    if (verified && context.mounted) {
      // This screen holds a snapshot of the turn from before the upgrade and
      // has no way to refresh it in place (Q-5-style: no re-fetch), so send
      // the reader back to the inbox, focused on this same letter, to open
      // it again and see the now-unlocked content.
      context.go(Routes.synastryLettersPath(widget.turn.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final turn = widget.turn;

    return AppScaffold(
      key: SynastryKey.readingScreen,
      title: l10n.synastryReadingScreenTitle,
      paddingAll: EdgeInsets.zero,
      paddingAppBar: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: switch (turn.contentAccess) {
          SynastryContentAccess.full => SynastryReadingFull(
            turn: turn,
            partnerName: widget.partnerName,
            tabIndex: _tabIndex,
            onTabChanged: (index) => setState(() => _tabIndex = index),
          ),
          SynastryContentAccess.teaser => SynastryReadingTeaser(
            turn: turn,
            onUpgrade: () => _handleUpgrade(context),
          ),
          SynastryContentAccess.locked ||
          SynastryContentAccess.sealed ||
          null => SynastryReadingLockedState(
            onUpgrade: () => _handleUpgrade(context),
          ),
        },
      ),
    );
  }
}

/// GoRouter `extra` for `Routes.synastryReading`: the already-opened turn
/// plus the partner name already resolved upstream, carried forward so this
/// screen never re-fetches (mirrors `journalDetail`'s required `extra`, and
/// [SynastrySealedEnvelopeArgs] one screen back).
class SynastryReadingArgs {
  const SynastryReadingArgs({required this.turn, this.partnerName});

  final SynastryTurn turn;
  final String? partnerName;
}
