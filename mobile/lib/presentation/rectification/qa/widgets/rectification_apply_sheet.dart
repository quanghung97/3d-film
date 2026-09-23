import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E7's apply confirm sheet (Figma `323:2173` `Frame 35`, over
/// backdrop `323:2148`): confirms [proposedTime] as the session's selected
/// birth time. `Xác nhận áp dụng` dispatches `REQ-RECT-02`'s apply through
/// the already-started `RectificationQaBloc`; `Quay lại` dismisses with no
/// state change.
///
/// Opened via `AppBottomSheet.show` from `RectificationQaScreen`'s result
/// card, wrapped in `BlocProvider.value` so this sheet shares that same
/// bloc instance rather than resolving its own.
class RectificationApplySheet extends StatelessWidget {
  const RectificationApplySheet({required this.proposedTime, super.key});

  final ProposedTime proposedTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return BlocConsumer<RectificationQaBloc, RectificationQaState>(
      listenWhen: (previous, current) =>
          previous.applyStatus != current.applyStatus,
      listener: (context, state) => _handleApplyStatus(context, state, l10n),
      builder: (context, state) {
        final isApplying = state.applyStatus == AppBlocStatus.loading;

        return Padding(
          key: RectificationKey.applySheet,
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Stack(
            children: [
              const Positioned.fill(child: AppDialogBg()),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //* Header Section: static caption over the gradient
                    //* selected-time value (Figma `323:2175`).
                    Text(
                      l10n.rectificationApplySheetTimeLabel,
                      style: body.text4.semibold.copyWith(
                        color: colors.text.darkBlue.primary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    TextGradient(
                      gradient: AppGradients.primaryBorder,
                      child: Text(
                        proposedTime.formattedTime,
                        key: RectificationKey.applySheetTimeValue,
                        style: body.text1.semibold,
                      ),
                    ),
                    SizedBox(height: 20.r),
                    //* Warning Section: free-swap-window notice, with its
                    //* styled "2 ngày"/"2 days" run rendered through the
                    //* same brand gradient (Figma `323:2178`,
                    //* `HAS_RICH_RUNS=['5', '4']`).
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.chip.defaultBackground,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(14.r),
                        child: Text.rich(
                          _gradientHighlightedText(
                            text: l10n.rectificationApplySheetWarning,
                            highlight:
                                l10n.rectificationApplySheetWarningHighlight,
                            style: body.text4.copyWith(
                              color: colors.text.darkBlue.primary,
                              height: 1.3.h,
                              letterSpacing: 0,
                            ),
                          ),
                          key: RectificationKey.applySheetWarning,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.r),
                    //* Actions Section: primary Confirm applies
                    //* `REQ-RECT-02`; tertiary Back dismisses with no state
                    //* change (Figma `323:2180`).
                    AppButton(
                      buttonKey: RectificationKey.applySheetConfirmButton,
                      label: l10n.rectificationApplySheetConfirmButton,
                      enabled: !isApplying,
                      onPressed: () => context.read<RectificationQaBloc>().add(
                        RectificationQaEvent.applyRequested(proposedTime.id),
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    AppButton(
                      buttonKey: RectificationKey.applySheetBackButton,
                      label: l10n.rectificationApplySheetBackButton,
                      variant: AppButtonVariant.tertiary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Success closes the sheet, surfaces `N-RECT-02`, and routes to the
  /// recommendation/swap screen. Failure surfaces the error without closing
  /// the sheet, so the user can retry.
  void _handleApplyStatus(
    BuildContext context,
    RectificationQaState state,
    AppLocalizations l10n,
  ) {
    switch (state.applyStatus) {
      case AppBlocStatus.success:
        Navigator.of(context).pop();
        AppToast.show(message: l10n.rectificationApplyToastSuccess);
        context.go(Routes.rectificationSwap);
      case AppBlocStatus.failure:
        AppToast.show(
          message: state.error.displayErrorWithNull,
          type: AppToastType.error,
        );
      case AppBlocStatus.initial:
      case AppBlocStatus.loading:
      case AppBlocStatus.refreshing:
        break;
    }
  }
}

/// Splits [text] into a small run tree so the first occurrence of
/// [highlight] renders through the shared brand gradient — mirrors
/// `rectification_intro_screen.dart`'s `_highlightedParagraph`, but the
/// styled run here is a gradient fill rather than a solid colour
/// (`styleOverrideTable` run `'4'`), so it renders through a `WidgetSpan`
/// wrapping the shared [TextGradient] instead of a plain colored
/// `TextSpan`.
TextSpan _gradientHighlightedText({
  required String text,
  required String highlight,
  required TextStyle style,
}) {
  final index = text.indexOf(highlight);
  if (index < 0) return TextSpan(text: text, style: style);

  return TextSpan(
    children: [
      TextSpan(text: text.substring(0, index), style: style),
      WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: TextGradient(
          gradient: AppGradients.primaryBorder,
          child: Text(highlight, style: style),
        ),
      ),
      TextSpan(text: text.substring(index + highlight.length), style: style),
    ],
  );
}
