import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/progress/app_segmented_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/screening/widgets/rectification_screening_card.dart';

/// Screen E2 of the rectification flow: the SRS `V-01`/`V-03`/`V-05`
/// screening question, rendered as one screen with two states (Figma
/// `268:1356` collapsed / `736:9674` time-picker expanded — the only
/// difference is the inline `AppTimePicker` under case 1).
class RectificationScreeningScreen extends StatelessWidget {
  const RectificationScreeningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<
      RectificationScreeningBloc,
      RectificationScreeningState
    >(
      listener: (context, state) {
        if (state.status == AppBlocStatus.success && state.sessionId != null) {
          context.push(Routes.rectificationQaPath(state.sessionId!));
        }
      },
      builder: (context, state) {
        final bloc = context.read<RectificationScreeningBloc>();

        return AppScaffold(
          key: RectificationKey.screeningScreen,
          title: l10n.rectificationScreenTitle,
          // Figma `268:1383` is 16px, not AppScaffold's default 24px — at 24
          // the title runs under the step indicator (`297:1276`).
          titleTextStyle: context.textTheme.body.text3.semibold.copyWith(
            color: context.appColors.text.base.white,
          ),
          trailing: _StepIndicator(label: l10n.rectificationScreeningStepLabel),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //* Eyebrow Row Section: duplicates the top-bar step
                      //* label per Figma (`286:1114`) — a real design
                      //* redundancy, implemented as-is (see handoff report).
                      _EyebrowRow(label: l10n.rectificationScreeningStepLabel),
                      SizedBox(height: AppSpacing.lg),
                      //* Screening Card Section: heading, case selection,
                      //* inline picker, and the period-chip section.
                      RectificationScreeningCard(
                        state: state,
                        onCaseSelected: (value) => bloc.add(
                          RectificationScreeningEvent.caseSelected(value),
                        ),
                        onTimeChanged: (value) => bloc.add(
                          RectificationScreeningEvent.timeChanged(value),
                        ),
                        onPeriodSelected: (value) => bloc.add(
                          RectificationScreeningEvent.periodSelected(value),
                        ),
                        onCaseNoteToggled: () => bloc.add(
                          const RectificationScreeningEvent.caseNoteToggled(),
                        ),
                        onCaseNoteChanged: (value) => bloc.add(
                          RectificationScreeningEvent.caseNoteChanged(value),
                        ),
                        onPeriodNoteToggled: () => bloc.add(
                          const RectificationScreeningEvent.periodNoteToggled(),
                        ),
                        onPeriodNoteChanged: (value) => bloc.add(
                          RectificationScreeningEvent.periodNoteChanged(value),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              //* Bottom CTA Section: primary Continue button, disabled until
              //* the active case has a resolved range (SRS `V-05`).
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: AppButton(
                  buttonKey: RectificationKey.screeningContinueButton,
                  label: l10n.rectificationScreeningContinueButton,
                  enabled: state.canContinue && !state.isSubmitting,
                  onPressed: () => bloc.add(
                    const RectificationScreeningEvent.continueRequested(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Figma `Frame 27` (`297:1276`): the segmented progress bar over the step
/// label, mounted in the top bar's trailing slot.
class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const AppSegmentedProgress(total: 3, current: 1),
          SizedBox(height: 6.h),
          Text(
            label,
            key: RectificationKey.screeningStepLabel,
            style: context.textTheme.normal.text4Caption.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma `eyebrow-row` (`286:1114`): a Lora-styled restatement of the same
/// step label that already renders in the top bar's trailing slot above.
class _EyebrowRow extends StatelessWidget {
  const _EyebrowRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(
        label,
        style: context.textTheme.body.text4.semibold.copyWith(
          color: context.appColors.text.base.white,
        ),
      ),
    );
  }
}
