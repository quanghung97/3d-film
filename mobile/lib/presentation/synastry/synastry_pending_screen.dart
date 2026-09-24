import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// F-05 (`412:5668`): full-screen progress view pushed once a reading is
/// accepted.
///
/// Shows progress only — no score, timeline or reveal copy. The sealed
/// envelope ritual (F-06) owns rendering the actual result once it lands.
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
      listener: (context, state) => Navigator.of(context).pop(),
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
