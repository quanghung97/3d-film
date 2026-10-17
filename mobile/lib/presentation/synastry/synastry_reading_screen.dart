import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/app_blur_unlock_viewport.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/paywall/entities/paywall_result.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/reading/widgets/synastry_reading_full.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_locked_state.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_sealed_error_state.dart';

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
/// An opened turn always renders the full reading composition. Locked/sealed
/// projections remain redacted and show the access state instead.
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
    super.initState();
    // Arriving from F-06 the shared bloc has already opened this turn and is
    // streaming it, and re-requesting would re-emit the success the envelope
    // is still listening for — which replaces this route with itself, over and
    // over. Only an arrival that did not come through the envelope (a tapped
    // notification pushes straight here) has an open left to make.
    final flow = context.read<SynastryReadingFlowBloc>();
    if (flow.state.turn?.id == _turnId) return;
    flow.add(SynastryReadingFlowEvent.openRequested(_turnId));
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
      body: AppBlurUnlockViewport(
        key: SynastryKey.readingViewport,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: switch (widget.turn.contentAccess) {
            SynastryContentAccess.full =>
              BlocBuilder<SynastryReadingFlowBloc, SynastryReadingFlowState>(
                // Only the narrative depends on the stream; the rest of the
                // reading is settled data carried in on `turn`.
                buildWhen: (previous, current) =>
                    previous.turn != current.turn ||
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
                        isTurnDone:
                            flow.streamStatus == SynastryStreamStatus.completed,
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

/// Loads an already-opened turn by ID and renders its reading on this route.
class SynastryReadingLaunchScreen extends StatefulWidget {
  const SynastryReadingLaunchScreen({
    required this.turnId,
    required this.loadTurn,
    super.key,
  });

  final String turnId;
  final Future<SynastryTurn> Function(String) loadTurn;

  @override
  State<SynastryReadingLaunchScreen> createState() =>
      _SynastryReadingLaunchScreenState();
}

class _SynastryReadingLaunchScreenState
    extends State<SynastryReadingLaunchScreen> {
  bool _isResolving = true;
  bool _lookupFailed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    setState(() {
      _isResolving = true;
      _lookupFailed = false;
    });
    try {
      final turn = await widget.loadTurn(widget.turnId);
      if (!mounted) return;
      if (ModalRoute.isCurrentOf(context) == false ||
          GoRouter.of(context).state.uri.path !=
              Routes.synastryReadingLaunchPath(widget.turnId)) {
        setState(() {
          _isResolving = false;
          _lookupFailed = true;
        });
        return;
      }
      if (turn.id != widget.turnId) {
        throw const AppFailure(AppFailureReason.resourceNotFound);
      }
      switch (turn.status) {
        case SynastryTurnStatus.answeredSealed:
        case SynastryTurnStatus.pending:
        case SynastryTurnStatus.failed:
          final location = turn.status == SynastryTurnStatus.answeredSealed
              ? Routes.synastryResultPath(widget.turnId)
              : Routes.synastryLettersPath(widget.turnId);
          context.pushReplacement(location);
          return;
        case SynastryTurnStatus.answeredOpened:
        case SynastryTurnStatus.answeredLocked:
          setState(() => _isResolving = false);
          context.read<SynastryReadingFlowBloc>().add(
            SynastryReadingFlowEvent.openRequested(widget.turnId),
          );
      }
    } on AppFailure {
      if (!mounted) return;
      setState(() {
        _isResolving = false;
        _lookupFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<SynastryReadingFlowBloc, SynastryReadingFlowState>(
      builder: (context, state) {
        final turn = state.turn;
        if (!_isResolving &&
            !_lookupFailed &&
            state.status == AppBlocStatus.success &&
            turn?.id == widget.turnId) {
          return BlocProvider(
            create: (_) => SynastryReadingTabCubit(),
            child: SynastryReadingScreen(turn: turn!),
          );
        }
        return AppScaffold(
          title: l10n.synastryReadingScreenTitle,
          body: Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child:
                !_isResolving &&
                    (_lookupFailed || state.status == AppBlocStatus.failure)
                ? SynastrySealedErrorState(
                    title: l10n.synastryResultOpenErrorTitle,
                    description: l10n.synastryLettersErrorDescription,
                    retryLabel: l10n.synastryLettersRetry,
                    onRetry: _open,
                  )
                : const Center(child: AppCircularProgress()),
          ),
        );
      },
    );
  }
}
