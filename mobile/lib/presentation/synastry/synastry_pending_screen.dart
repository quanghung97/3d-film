import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/presentation/synastry/synastry_pending/widgets/synastry_pending_content.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/synastry_sealed_envelope_screen.dart';

/// F-05 (`2753:6823`): full-screen progress view pushed once a reading is
/// accepted.
///
/// Shows progress only — no score, timeline or reveal copy. Once the reading
/// lands, this view hands off to the sealed envelope (F-06), which owns the
/// reveal and the Free-vs-Pro decision that rides on it.
class SynastryPendingScreen extends StatelessWidget {
  const SynastryPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SynastryWorkflowBloc, SynastryWorkflowState>(
      listenWhen: (previous, current) {
        final wasPending =
            previous.pendingTurn?.status == SynastryTurnStatus.pending;
        if (!wasPending) return false;
        final turn = current.pendingTurn;
        return turn == null || turn.status != SynastryTurnStatus.pending;
      },
      listener: (context, state) {
        final turn = state.pendingTurn;
        final workflow = context.read<SynastryWorkflowBloc>();
        // Leave this view either way: it only ever showed progress.
        Navigator.of(context).pop();
        // Clear the turn so re-entering the tab does not resume polling a
        // reading that is already answered.
        context.read<SynastryWorkflowBloc>().add(
          const SynastryWorkflowEvent.submissionHandled(),
        );
        if (turn == null) return;
        if (turn.status == SynastryTurnStatus.failed) {
          // A refunded failure has no envelope to open; the tab's own toast
          // and the refreshed wallet tell that story.
          return;
        }
        // The reading is sealed, so go to its envelope (F-06) rather than
        // straight to the reading: opening it is a deliberate act, and it is
        // what resolves Free-vs-Pro before any narrative is streamed.
        GoRouter.of(context).push(
          Routes.synastryResultPath(turn.id),
          extra: SynastrySealedEnvelopeArgs(
            relationshipIntent: turn.relationshipIntent,
            onOpened: (_) {
              if (!workflow.isClosed) {
                workflow.add(const SynastryWorkflowEvent.refreshed());
              }
            },
          ),
        );
      },
      // `AppScaffold` supplies the themed background, safe area and the
      // top-bar's back button + title, matching Figma's `top-bar` 412:5710.
      child: AppScaffold(
        key: SynastryKey.pendingScreen,
        title: '',
        paddingAll: EdgeInsets.zero,
        paddingAppBar: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        body: BlocBuilder<SynastryWorkflowBloc, SynastryWorkflowState>(
          buildWhen: (previous, current) =>
              previous.pendingTurn?.progressPercent !=
              current.pendingTurn?.progressPercent,
          builder: (context, state) => SynastryPendingContent(
            progressPercent: state.pendingTurn?.progressPercent ?? 0,
          ),
        ),
      ),
    );
  }
}
