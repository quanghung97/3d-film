import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';
import 'package:lifelight/presentation/rectification/screening/rectification_screening_options.dart';
import 'package:lifelight/presentation/rectification/screening/widgets/rectification_screening_card.dart';
import 'package:lifelight/presentation/rectification/screening/widgets/rectification_screening_step_indicator.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Screen E2 of the rectification flow: the SRS `V-01`/`V-03`/`V-05`
/// screening question, rendered as one screen with two states (Figma
/// `2174:24850` collapsed / `2174:24925` time-picker expanded — the only
/// difference is the inline `AppTimePicker` under case 1).
class RectificationScreeningScreen extends StatelessWidget {
  const RectificationScreeningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<RectificationScreeningBloc, RectificationScreeningState>(
      builder: (context, state) {
        final bloc = context.read<RectificationScreeningBloc>();

        return AppScaffold(
          key: RectificationKey.screeningScreen,
          title: '',
          // Figma `2174:24876` is 16px, not AppScaffold's default 24px — at
          // 24 the title runs under the step indicator (`2174:24877`).
          titleTextStyle: context.textTheme.body.text3Intrinsic.semibold
              .copyWith(color: context.appColors.text.base.white),
          trailing: RectificationScreeningStepIndicator(
            label: l10n.rectificationScreeningStepLabel,
          ),
          onBack: () {
            if (context.canPop()) {
              context.pop();
              return;
            }

            // GO HOME
            context.goNamed(Routes.home);
          },
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: AppSpacing.xxl),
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
              //* the active case has a resolved range (SRS `V-05`). Routing
              //* is synchronous — the session itself starts on Screen E3.
              Padding(
                padding: EdgeInsets.only(top: AppSpacing.xl),
                child: AppButton(
                  buttonKey: RectificationKey.screeningContinueButton,
                  label: l10n.rectificationScreeningContinueButton,
                  size: AppButtonSize.l,
                  enabled: state.canContinue,
                  onPressed: () => context.push(
                    Routes.rectificationQaStart,
                    extra: _startArgs(state, l10n),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Packs the resolved selection for Screen E3, composing the localized
  /// recap here (this widget holds the `AppLocalizations` the `displayName`
  /// extensions need; `RectificationQaBloc` has no `BuildContext`).
  ///
  /// Only ever called behind `state.canContinue`, so the case and its range
  /// are both resolved.
  RectificationQaStartArgs _startArgs(
    RectificationScreeningState state,
    AppLocalizations l10n,
  ) {
    final caseLabel = state.selectedCase!.displayName(l10n);

    if (state.selectedCase == BirthTimeKnowledgeCase.knownTime) {
      final time = state.pickedTime!;
      return RectificationQaStartArgs(
        summary: l10n.rectificationQaScreeningSummaryKnownTime(
          caseLabel,
          time.toHHMM(),
        ),
        knownTime: time.toHHMM(),
        caseNote: state.caseNote,
        periodNote: state.periodNote,
      );
    }

    final period = state.selectedPeriod!;
    return RectificationQaStartArgs(
      summary: l10n.rectificationQaScreeningSummaryPeriod(
        caseLabel,
        period.displayName(l10n),
      ),
      estimatedWindow: period.window,
      caseNote: state.caseNote,
      periodNote: state.periodNote,
    );
  }
}
