import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/swap/widgets/rectification_swap_countdown.dart';
import 'package:lifelight/presentation/rectification/swap/widgets/rectification_time_option.dart';

/// Screen E8 of the rectification flow (Figma `319:1741`, đổi phương án):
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
        if (state.applyStatus == AppBlocStatus.failure) {
          AppToast.show(
            message: state.error.displayErrorWithNull,
            type: AppToastType.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<RectificationSwapBloc>();
        final session = state.session;

        return AppScaffold(
          key: RectificationKey.swapScreen,
          title: l10n.rectificationScreenTitle,
          body: state.isLoading || session == null
              ? const Center(child: AppCircularProgress())
              : _SwapBody(state: state, session: session, bloc: bloc),
        );
      },
    );
  }
}

class _SwapBody extends StatelessWidget {
  const _SwapBody({
    required this.state,
    required this.session,
    required this.bloc,
  });

  final RectificationSwapState state;
  final RectificationSession session;
  final RectificationSwapBloc bloc;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final remaining =
        session.freeSwapRemaining(DateTime.now()) ?? (days: 0, hours: 0);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xxl,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //* Countdown Section: the free-swap-window promo box
                  //* (Figma `321:1833`), G-05 hour-granular.
                  RectificationSwapCountdown(remaining: remaining),
                  SizedBox(height: AppSpacing.xl),
                  //* Explanation Section (Figma `321:1808`).
                  Text(
                    l10n.rectificationSwapExplanation,
                    textAlign: TextAlign.center,
                    style: body.text4.copyWith(color: colors.text.base.white),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  //* Deck Section: one `RectificationTimeOption` per
                  //* proposal (Figma `321:1809`), the locally selected one
                  //* highlighted.
                  Column(
                    children: [
                      for (final proposedTime in session.proposedTimes) ...[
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
                        if (proposedTime != session.proposedTimes.last)
                          SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        //* Bottom CTA Section: primary Apply, then the Rectify-again link
        //* (Figma `319:1778`).
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            0,
          ),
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
                      style: body.text5.copyWith(color: colors.text.base.white),
                    ),
                  ),
                  SizedBox(width: AppSpacing.xs),
                  AppButton(
                    buttonKey: RectificationKey.swapRectifyAgainLink,
                    label: l10n.rectificationSwapRectifyAgainLink,
                    variant: AppButtonVariant.link,
                    size: AppButtonSize.s,
                    leading: Assets.icons.iconRectifyAgain.svg(
                      width: 16.r,
                      height: 16.r,
                      colorFilter: ColorFilter.mode(
                        colors.text.accent,
                        BlendMode.srcIn,
                      ),
                    ),
                    onPressed: () => context.push(Routes.rectification),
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
