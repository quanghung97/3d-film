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
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/presentation/rectification/qa/rectification_qa_start_args.dart';
import 'package:lifelight/presentation/rectification/screening/widgets/rectification_time_sheet.dart';
import 'package:lifelight/presentation/rectification/screening/widgets/rectification_screening_card.dart';
import 'package:lifelight/presentation/rectification/screening/widgets/rectification_screening_step_indicator.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Screen E2 of the rectification flow: the screening question, answered as a
/// From / To birth-time window of at most 4 hours plus an optional note.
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
                      //* Screening Card Section: heading, From/To range and note.
                      RectificationScreeningCard(
                        state: state,
                        onRangeStartTap: () => RectificationTimeSheet.show(
                          context,
                          title: l10n.rectificationScreeningRangeFromLabel,
                          initial:
                              state.rangeStart ??
                              const TimeOfDay(hour: 6, minute: 0),
                          onSaved: (time) => bloc.add(
                            RectificationScreeningEvent.rangeStartChanged(time),
                          ),
                        ),
                        onRangeEndTap: () => RectificationTimeSheet.show(
                          context,
                          title: l10n.rectificationScreeningRangeToLabel,
                          initial:
                              state.rangeEnd ??
                              const TimeOfDay(hour: 9, minute: 0),
                          onSaved: (time) => bloc.add(
                            RectificationScreeningEvent.rangeEndChanged(time),
                          ),
                        ),
                        onNoteToggled: () => bloc.add(
                          const RectificationScreeningEvent.noteToggled(),
                        ),
                        onNoteChanged: (value) => bloc.add(
                          RectificationScreeningEvent.noteChanged(value),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              //* Bottom CTA Section: primary Continue button, disabled until
              //* the range is valid (From/To set, 0 < length <= 4h). Routing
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

  /// Packs the resolved range for Screen E3, composing the localized recap
  /// here (this widget holds the `AppLocalizations`; `RectificationQaBloc`
  /// has no `BuildContext`).
  ///
  /// Only ever called behind `state.canContinue`, so both bounds are set.
  RectificationQaStartArgs _startArgs(
    RectificationScreeningState state,
    AppLocalizations l10n,
  ) {
    final start = state.rangeStart!.toHHMM();
    final end = state.rangeEnd!.toHHMM();

    return RectificationQaStartArgs(
      summary: l10n.rectificationQaScreeningSummaryRange(
        l10n.rectificationScreeningRangeTitle,
        start,
        end,
      ),
      estimatedWindow: TimeWindow(start: start, end: end),
      caseNote: state.note,
    );
  }
}
