import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/screening/widgets/rectification_range_field.dart';

/// Screen E2's screening question: the birth-time window the user remembers
/// (From / To, at most 4 hours) plus one optional note.
///
/// Sits directly on the dark app background, so every fill and label here is
/// light-on-dark. A dumb widget: all data flows in via [state] and callbacks.
class RectificationScreeningCard extends StatelessWidget {
  const RectificationScreeningCard({
    required this.state,
    required this.onRangeStartTap,
    required this.onRangeEndTap,
    required this.onNoteToggled,
    required this.onNoteChanged,
    super.key,
  });

  final RectificationScreeningState state;
  final VoidCallback onRangeStartTap;
  final VoidCallback onRangeEndTap;
  final VoidCallback onNoteToggled;
  final ValueChanged<String> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        //* Heading Section: the screen's question and its rationale.
        Text(
          l10n.rectificationScreeningTitle,
          key: RectificationKey.screeningTitle,
          textAlign: TextAlign.center,
          style: body.text2Intrinsic.semibold.copyWith(
            color: colors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        // No extra layer opacity: `tx-base-white secondary` is already 80%
        // white, and stacking 60% on it fell to ~4.7:1 on the darkest part of
        // the sky and below 4.5:1 wherever the artwork is lighter.
        Text(
          l10n.rectificationScreeningSubtitle,
          key: RectificationKey.screeningSubtitle,
          textAlign: TextAlign.center,
          style: body.text4Intrinsic.copyWith(
            color: colors.text.base.whiteSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        //* Range Section: title, From / To fields, and the inline error.
        Text(
          l10n.rectificationScreeningRangeTitle,
          key: RectificationKey.screeningRangeTitle,
          style: body.text3Intrinsic.semibold.copyWith(
            color: colors.text.base.white,
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: RectificationRangeField(
                label: l10n.rectificationScreeningRangeFromLabel,
                value: state.rangeStart,
                fieldKey: RectificationKey.screeningRangeStartField,
                onTap: onRangeStartTap,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: RectificationRangeField(
                label: l10n.rectificationScreeningRangeToLabel,
                value: state.rangeEnd,
                fieldKey: RectificationKey.screeningRangeEndField,
                onTap: onRangeEndTap,
              ),
            ),
          ],
        ),
        if (state.hasInvalidRange) ...[
          SizedBox(height: AppSpacing.sm),
          Text(
            l10n.rectificationScreeningRangeError,
            key: RectificationKey.screeningRangeError,
            style: body.text5Intrinsic128.medium.copyWith(
              color: colors.status.error,
            ),
          ),
        ],
        SizedBox(height: AppSpacing.md),
        //* Note Section: one optional note for the whole screening.
        _ExpandableNote(
          expanded: state.noteExpanded,
          note: state.note,
          toggleKey: RectificationKey.screeningNoteToggle,
          iconKey: RectificationKey.screeningNoteIcon,
          inputKey: RectificationKey.screeningNoteInput,
          counterKey: RectificationKey.screeningNoteCounter,
          onToggled: onNoteToggled,
          onChanged: onNoteChanged,
        ),
      ],
    );
  }
}

/// The `trigger-link` + textarea pattern (Figma `2174:24897`).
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
                  colors.border.strong,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Text(
                expanded
                    ? l10n.rectificationScreeningNoteHide
                    : l10n.rectificationScreeningNoteAdd,
                style: body.text5Intrinsic128.medium.copyWith(
                  color: colors.text.base.white,
                ),
              ),
            ],
          ),
        ),
        if (expanded) ...[
          SizedBox(height: AppSpacing.sm),
          AppInput(
            type: AppInputType.textarea,
            tone: AppInputTone.dark,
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
