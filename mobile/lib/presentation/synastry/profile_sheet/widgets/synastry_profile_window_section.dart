import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_field.dart';

/// Reading-window selector for the partner profile.
class SynastryProfileWindowSection extends StatelessWidget {
  const SynastryProfileWindowSection({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final SynastryWindowPreset value;
  final ValueChanged<SynastryWindowPreset> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    final textStyle = typography.body.text4.copyWith(
      fontSize: 14.sp,
      height: 20 / 14,
    );

    return SynastryProfileSheetField(
      label: l10n.synastryWindowLabel,
      child: Container(
        height: 46.h,
        padding: EdgeInsets.symmetric(horizontal: 14.r),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<SynastryWindowPreset>(
            key: SynastryKey.profileRange,
            value: value,
            isExpanded: true,
            style: textStyle,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 22.r,
              color: colors.text.primary.withValues(alpha: 0.5),
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            items: [
              for (final option in SynastryWindowPreset.values)
                DropdownMenuItem(
                  key: option == SynastryWindowPreset.sevenYears
                      ? SynastryKey.rangeDropdown
                      : null,
                  value: option,
                  child: Text(switch (option) {
                    SynastryWindowPreset.oneYear => l10n.synastryWindowOneYear,
                    SynastryWindowPreset.threeYears =>
                      l10n.synastryWindowThreeYears,
                    SynastryWindowPreset.sevenYears =>
                      l10n.synastryWindowSevenYears,
                  }),
                ),
            ],
            onChanged: (selected) {
              if (selected != null) {
                onChanged(selected);
              }
            },
          ),
        ),
      ),
    );
  }
}
