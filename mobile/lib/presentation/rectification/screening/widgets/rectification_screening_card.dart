import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_card_select_option.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/screening/rectification_screening_options.dart';

/// The `AppDialogBg` card holding Screen E2's screening question (Figma
/// `798:6756` / `268:1487` `ContentSet`). A dumb widget: all data flows in via
/// [state] and callbacks, mirroring `OnboardingProfileCard`.
class RectificationScreeningCard extends StatelessWidget {
  const RectificationScreeningCard({
    required this.state,
    required this.onCaseSelected,
    required this.onTimeChanged,
    required this.onPeriodSelected,
    required this.onCaseNoteToggled,
    required this.onCaseNoteChanged,
    required this.onPeriodNoteToggled,
    required this.onPeriodNoteChanged,
    super.key,
  });

  final RectificationScreeningState state;
  final ValueChanged<BirthTimeKnowledgeCase> onCaseSelected;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final ValueChanged<BirthPeriod> onPeriodSelected;
  final VoidCallback onCaseNoteToggled;
  final ValueChanged<String> onCaseNoteChanged;
  final VoidCallback onPeriodNoteToggled;
  final ValueChanged<String> onPeriodNoteChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Stack(
      children: [
        const Positioned.fill(child: AppDialogBg()),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xxl,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //* Heading Section: explains why the screen exists (Figma
              //* `268:1488`).
              Column(
                children: [
                  Text(
                    l10n.rectificationScreeningTitle,
                    key: RectificationKey.screeningTitle,
                    textAlign: TextAlign.center,
                    style: body.text2.semibold.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.rectificationScreeningSubtitle,
                    key: RectificationKey.screeningSubtitle,
                    textAlign: TextAlign.center,
                    style: body.text4.copyWith(
                      color: colors.text.muted.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              //* Date Section: the three SRS `V-05` screening cases, the
              //* inline picker (case 1 only), and this section's own note.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rectificationScreeningTitle,
                    style: body.text3.semibold.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Column(
                    children: [
                      for (final knowledgeCase
                          in BirthTimeKnowledgeCase.values) ...[
                        if (knowledgeCase !=
                            BirthTimeKnowledgeCase.values.first)
                          SizedBox(height: AppSpacing.sm),
                        AppCardSelectOption(
                          key: RectificationKey.screeningCaseOption(
                            knowledgeCase.name,
                          ),
                          label: knowledgeCase.displayName(l10n),
                          selected: state.selectedCase == knowledgeCase,
                          showTrailingIcon:
                              knowledgeCase != BirthTimeKnowledgeCase.unknown,
                          onTap: () => onCaseSelected(knowledgeCase),
                        ),
                        if (knowledgeCase == BirthTimeKnowledgeCase.knownTime &&
                            state.showsTimePicker) ...[
                          SizedBox(height: AppSpacing.sm),
                          AppTimePicker(
                            key: RectificationKey.screeningTimePicker,
                            initialTime:
                                state.pickedTime ??
                                const TimeOfDay(hour: 16, minute: 0),
                            onChanged: onTimeChanged,
                          ),
                        ],
                      ],
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _ExpandableNote(
                    expanded: state.caseNoteExpanded,
                    note: state.caseNote,
                    toggleKey: RectificationKey.screeningNoteToggle,
                    iconKey: RectificationKey.screeningNoteIcon,
                    inputKey: RectificationKey.screeningNoteInput,
                    counterKey: RectificationKey.screeningNoteCounter,
                    onToggled: onCaseNoteToggled,
                    onChanged: onCaseNoteChanged,
                  ),
                ],
              ),
              if (state.showsPeriodChips) ...[
                SizedBox(height: AppSpacing.lg),
                //* Time Estimate Section: the six birth-period chips and this
                //* section's own note (hidden for case 1, `V-03`).
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.rectificationScreeningTimeEstimateTitle,
                      style: body.text3.semibold.copyWith(
                        color: colors.text.darkBlue.primary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md),
                    Wrap(
                      key: RectificationKey.screeningPeriodChipsGrid,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final period in BirthPeriod.values)
                          AppChip(
                            key: RectificationKey.screeningPeriodChip(
                              period.name,
                            ),
                            label: period.displayName(l10n),
                            selected: state.selectedPeriod == period,
                            onTap: () => onPeriodSelected(period),
                          ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.md),
                    _ExpandableNote(
                      expanded: state.periodNoteExpanded,
                      note: state.periodNote,
                      toggleKey: RectificationKey.screeningPeriodNoteToggle,
                      iconKey: RectificationKey.screeningPeriodNoteIcon,
                      inputKey: RectificationKey.screeningPeriodNoteInput,
                      counterKey: RectificationKey.screeningPeriodNoteCounter,
                      onToggled: onPeriodNoteToggled,
                      onChanged: onPeriodNoteChanged,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The `trigger-link` + textarea pattern repeated twice on this screen
/// (Figma `286:1085` / `286:1095`) — identical shell, independent state.
class _ExpandableNote extends StatelessWidget {
  const _ExpandableNote({
    required this.expanded,
    required this.note,
    required this.toggleKey,
    required this.iconKey,
    required this.inputKey,
    required this.counterKey,
    required this.onToggled,
    required this.onChanged,
  });

  final bool expanded;
  final String note;
  final Key toggleKey;
  final Key iconKey;
  final Key inputKey;
  final Key counterKey;
  final VoidCallback onToggled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          key: toggleKey,
          onTap: onToggled,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Assets.icons.iconEditNote.svg(
                key: iconKey,
                width: 14.r,
                height: 14.r,
                colorFilter: ColorFilter.mode(
                  colors.text.yellow.primary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Text(
                expanded
                    ? l10n.rectificationScreeningNoteHide
                    : l10n.rectificationScreeningNoteAdd,
                style: body.text5.medium.copyWith(
                  color: colors.text.darkBlue.primary,
                ),
              ),
            ],
          ),
        ),
        if (expanded) ...[
          SizedBox(height: AppSpacing.sm),
          AppInput(
            type: AppInputType.textarea,
            maxLength: 250,
            initialValue: note,
            placeholder: l10n.rectificationScreeningNotePlaceholder,
            onChanged: onChanged,
            fieldKey: inputKey,
            counterKey: counterKey,
          ),
        ],
      ],
    );
  }
}
