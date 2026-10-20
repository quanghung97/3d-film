import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

/// F-05 (`412:5668`): full-screen progress view pushed once a reading is
/// accepted.
///
/// Shows progress only — no score, timeline or reveal copy. Once the reading
/// lands, this view hands off to the sealed envelope (F-06), which owns the
/// reveal and the Free-vs-Pro decision that rides on it.
class SynastryPendingScreen extends StatelessWidget {
  const SynastryPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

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
        title: l10n.synastryScreenTitle,
        paddingAll: EdgeInsets.zero,
        paddingAppBar: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Frame 55 (404x165) deliberately bleeds past the 358pt content
              // width, like `AppLifemapCta`'s western artwork.
              SizedBox(
                height: 165.h,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: -23.w,
                      top: 0,
                      child: Assets.images.synastry.imageSynastryHandsReaching1
                          .image(width: 201.w, height: 109.h),
                    ),
                    Positioned(
                      left: 189.w,
                      top: 11.h,
                      child: Assets.images.synastry.imageSynastryHandsReaching2
                          .image(width: 192.w, height: 154.h),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              Text(
                l10n.synastryPendingTitle,
                key: SynastryKey.pendingTitle,
                textAlign: TextAlign.center,
                style: typography.body.text1Intrinsic.semibold.copyWith(
                  color: colors.text.base.white,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                l10n.synastryPendingSubtitle,
                textAlign: TextAlign.center,
                style: typography.body.text4Intrinsic.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
