import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/paywall/entities/paywall_result.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_full.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_locked_state.dart';

/// F-07 (`431:8136` overview / `461:9427` Koota detail): the opened Synastry
/// reading, replacing F-06's envelope once it opens (see [SynastryReadingArgs]
/// and the reading `ShellRoute` in `app_router.dart`).
///
/// The settled reading arrives through [turn], a plain immutable domain
/// entity, and is never re-fetched — the same handoff `journalDetail` uses for
/// its `JournalEntry`. Only the *narrative* is read off
/// [SynastryReadingFlowBloc], and only while it is still streaming: that bloc
/// is provided by the shell above both routes, so the subscription F-06
/// started survives the `pushReplacement` into this screen. Once the stream
/// completes or drops, `turn.resultText` is what renders.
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
  String get _turnId => widget.turn.id;

  @override
  void initState() {
    context.read<SynastryReadingFlowBloc>().add(
      SynastryReadingFlowEvent.openRequested(_turnId),
    );

    super.initState();
    // Any initialization logic for the reading screen can go here.
  }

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
        child: switch (widget.turn.contentAccess) {
          SynastryContentAccess.full || SynastryContentAccess.teaser =>
            BlocBuilder<SynastryReadingFlowBloc, SynastryReadingFlowState>(
              // Only the narrative depends on the stream; the rest of the
              // reading is settled data carried in on `turn`.
              buildWhen: (previous, current) =>
                  previous.streamedText != current.streamedText ||
                  previous.streamStatus != current.streamStatus,
              builder: (context, flow) =>
                  BlocBuilder<SynastryReadingTabCubit, SynastryReadingTab>(
                    builder: (context, tab) => SynastryReadingFull(
                      turn: flow.turn ?? widget.turn,
                      partnerName: widget.partnerName,
                      tabIndex: tab.index,
                      onTabChanged: context
                          .read<SynastryReadingTabCubit>()
                          .selectIndex,
                      streamedText: flow.streamedText,
                      isStreaming: flow.isStreaming,
                    ),
                  ),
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
