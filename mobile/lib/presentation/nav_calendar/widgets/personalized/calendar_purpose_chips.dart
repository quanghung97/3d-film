import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/muhurta_purpose_display.dart';

const _priorityPurposes = <MuhurtaPurpose>[
  MuhurtaPurpose.finance,
  MuhurtaPurpose.weddings,
  MuhurtaPurpose.contract,
];

/// The Personalized Calendar's purpose filter (Figma `chips-grid-time`
/// `2312:17982`): one chip per muhurta purpose, scrolling sideways.
class CalendarPurposeChips extends StatelessWidget {
  const CalendarPurposeChips({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final MuhurtaPurpose selected;
  final ValueChanged<MuhurtaPurpose> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final purposes = [
      ..._priorityPurposes,
      ...MuhurtaPurpose.values.where(
        (purpose) => !_priorityPurposes.contains(purpose),
      ),
    ];

    return SingleChildScrollView(
      key: CalendarKey.purposeChips,
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, purpose) in purposes.indexed) ...[
            if (index > 0) SizedBox(width: 8.w),
            Semantics(
              key: CalendarKey.purposeChip(purpose.name),
              button: true,
              selected: purpose == selected,
              label: purpose.label(l10n),
              excludeSemantics: true,
              onTap: () => onSelected(purpose),
              child: AppChip(
                label: purpose.label(l10n),
                selected: purpose == selected,
                unselectedBackground: colors.bg.unactive,
                unselectedLabelColor: colors.text.base.white,
                selectedLabelColor: colors.text.yellow.primary,
                onTap: () => onSelected(purpose),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
