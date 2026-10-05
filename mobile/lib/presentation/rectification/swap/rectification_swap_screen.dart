import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/loading/app_loading_dialog.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/swap/widgets/rectification_swap_countdown.dart';
import 'package:lifelight/presentation/rectification/swap/widgets/rectification_time_option.dart';

/// Screen E8 of the rectification flow (Figma `2174:24800`, đổi phương án):
/// lists every proposal for the applied session, lets the user pick a new
/// one, and commits it — free inside the free-swap window (`REQ-RECT-04`
/// / `REQ-RECT-003`), rejected with a typed quota failure outside it. No
/// step indicator (unlike E2/E3): this screen is reached after a session is
/// already `applied`, not part of the screening→Q&A progress.
class RectificationSwapScreen extends StatelessWidget {
  const RectificationSwapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RectificationSwapBloc, RectificationSwapState>(
      listenWhen: (previous, current) =>
          previous.applyStatus != current.applyStatus,
      listener: (context, state) {
        if (state.applyStatus.isLoading) {
          AppLoadingDialog.show();
        } else {
          AppLoadingDialog.dismiss();
        }
        if (state.applyStatus.isSuccess) {
          AppToast.show(message: l10n.updateSuccess);
          context.read<AuthBloc>().add(const AuthEvent.userUpdated());
        } else if (state.applyStatus == AppBlocStatus.failure) {
          AppToast.show(
            message: state.error.displayMessageOrGeneric(l10n),
            type: AppToastType.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<RectificationSwapBloc>();
        final recommendation = state.recommendation;

        return Stack(
          children: [
            AppScaffold(
              paddingAll: EdgeInsets.zero,
              key: RectificationKey.swapScreen,
              title: l10n.rectificationScreenTitle,
              // Figma `2174:24829` is Lora 500/20 at line height 25.6, not
              // `AppScaffold`'s 24sp default.
              titleTextStyle: context.textTheme.body.text2Intrinsic.medium
                  .copyWith(color: context.appColors.text.base.white),
              paddingAppBar: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(Routes.home);
                }
              },
              body: Stack(
                children: [
                  Positioned.fill(
                    child: Assets
                        .images
                        .rectification
                        .rectificationDecorationGate
                        .image(fit: BoxFit.fitWidth),
                  ),
                  state.isLoading || recommendation == null
                      ? const Center(child: AppCircularProgress())
                      : Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl,
                          ),
                          child: _SwapBody(state: state, bloc: bloc),
                        ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SwapBody extends StatelessWidget {
  const _SwapBody({required this.state, required this.bloc});

  final RectificationSwapState state;
  final RectificationSwapBloc bloc;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //* Countdown Section: the free-swap-window promo row
                  //* (Figma `2174:24832`), G-05 day-only (Option B).
                  RectificationSwapCountdown(
                    endTime:
                        state.recommendation?.freeSwapUntil ?? DateTime.now(),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  //* Explanation Section (Figma `2174:24837`).
                  Text(
                    l10n.rectificationSwapExplanation,
                    textAlign: TextAlign.center,
                    style: body.text4Intrinsic.copyWith(
                      color: colors.text.base.white,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  //* Deck Section: one `RectificationTimeOption` per
                  //* proposal (Figma `2174:24838`), the locally selected one
                  //* highlighted.
                  Column(
                    children: [
                      for (final proposedTime in state.proposedTimes) ...[
                        RectificationTimeOption(
                          key: RectificationKey.swapTimeOption(proposedTime.id),
                          proposedTime: proposedTime,
                          selected: state.selectedTimeId == proposedTime.id,
                          onTap: () => bloc.add(
                            RectificationSwapEvent.optionSelected(
                              proposedTime.id,
                            ),
                          ),
                        ),
                        if (proposedTime != state.proposedTimes.last)
                          SizedBox(height: 10.h),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        //* Bottom CTA Section: primary Apply, then the Rectify-again link
        //* (Figma `2174:24842`: 24px side padding around a 342-wide button,
        //* which the screen's own `paddingAll: EdgeInsets.zero` removes).
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: [
              AppButton(
                buttonKey: RectificationKey.swapApplyNewOptionButton,
                label: l10n.rectificationSwapApplyNewOptionButton,
                size: AppButtonSize.l,
                enabled: !state.isApplying && state.selectedTimeId != null,
                onPressed: () =>
                    bloc.add(const RectificationSwapEvent.applyRequested()),
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      l10n.rectificationSwapRectifyAgainPrompt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body.text5Intrinsic128.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.xs),
                  AppButton(
                    buttonKey: RectificationKey.swapRectifyAgainLink,
                    label: l10n.rectificationSwapRectifyAgainLink,
                    variant: AppButtonVariant.link,
                    size: AppButtonSize.s,
                    onPressed: () =>
                        context.pushReplacement(Routes.rectification),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
