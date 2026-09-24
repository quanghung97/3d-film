import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_turn_open_cubit.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_sealed_envelope.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_sealed_error_state.dart';

/// F-06 (`415:6636`): the sealed envelope for one answered Synastry turn.
///
/// Renders the envelope art and the two lines of "tap to open" copy only.
/// It never reads `resultText`, `result` or `dashaTimeline` off the opened
/// turn — [onOpened] forwards that value untouched for F-07 (not built yet)
/// to render.
///
/// [relationshipIntent] and [partnerName] are metadata the letters inbox
/// already resolved for this turn. Figma's sealed frame (`424:8023`) has no
/// visible text node for them — the mystery is the point — so they surface
/// only through the envelope's accessibility label, not an invented text row.
///
/// Expects a [SynastryTurnOpenCubit] provided by an ancestor (the router
/// route), matching how [SynastryLettersScreen] expects its bloc.
class SynastrySealedEnvelopeScreen extends StatelessWidget {
  const SynastrySealedEnvelopeScreen({
    required this.turnId,
    this.relationshipIntent,
    this.partnerName,
    this.onOpened,
    super.key,
  });

  final String turnId;
  final SynastryRelationshipIntent? relationshipIntent;
  final String? partnerName;

  /// Called exactly once when [turnId] is successfully opened.
  final ValueChanged<SynastryTurn>? onOpened;

  String? _semanticsLabel(AppLocalizations l10n) {
    final intent = relationshipIntent;
    if (intent == null && partnerName == null) return null;

    final intentLabel = switch (intent) {
      SynastryRelationshipIntent.love => l10n.synastryIntentLove,
      SynastryRelationshipIntent.friendship => l10n.synastryIntentFriendship,
      SynastryRelationshipIntent.partnership => l10n.synastryIntentPartnership,
      null => null,
    };
    final name = partnerName ?? l10n.synastryPartnerChartLabel;
    return intentLabel == null ? name : '$name · $intentLabel';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<SynastryTurnOpenCubit, SynastryTurnOpenState>(
      listenWhen: (previous, current) =>
          previous.status != AppBlocStatus.success &&
          current.status == AppBlocStatus.success &&
          current.turn != null,
      listener: (context, state) => onOpened?.call(state.turn!),
      child: AppScaffold(
        key: SynastryKey.sealedScreen,
        title: l10n.synastryResultScreenTitle,
        paddingAll: EdgeInsets.zero,
        paddingAppBar: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Center(
            child: BlocBuilder<SynastryTurnOpenCubit, SynastryTurnOpenState>(
              builder: (context, state) {
                if (state.status == AppBlocStatus.failure) {
                  return SynastrySealedErrorState(
                    title: l10n.synastryResultOpenErrorTitle,
                    description: l10n.synastryLettersErrorDescription,
                    retryLabel: l10n.synastryLettersRetry,
                    onRetry: () =>
                        context.read<SynastryTurnOpenCubit>().open(turnId),
                  );
                }

                return SynastrySealedEnvelope(
                  title: l10n.synastryResultSealedTitle,
                  subtitle: l10n.synastryResultSealedSubtitle,
                  isLoading: state.status == AppBlocStatus.loading,
                  semanticsLabel: _semanticsLabel(l10n),
                  onTap: () =>
                      context.read<SynastryTurnOpenCubit>().open(turnId),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// GoRouter `extra` for `Routes.synastryResult`, carrying the metadata the
/// letters inbox already resolved for the tapped turn so this screen does
/// not need a second fetch just to build its accessibility label. A
/// direct/deep-link arrival has no `extra` and simply opens with the id.
class SynastrySealedEnvelopeArgs {
  const SynastrySealedEnvelopeArgs({
    required this.relationshipIntent,
    this.partnerName,
  });

  final SynastryRelationshipIntent relationshipIntent;
  final String? partnerName;
}
