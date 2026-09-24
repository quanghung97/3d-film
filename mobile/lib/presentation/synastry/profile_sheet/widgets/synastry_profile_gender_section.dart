import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_field.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

/// Gender and sexual-orientation choices for the partner profile.
class SynastryProfileGenderSection extends StatelessWidget {
  const SynastryProfileGenderSection({
    required this.gender,
    required this.orientation,
    required this.onGenderSelected,
    required this.onOrientationSelected,
    super.key,
  });

  final SynastryProfileGender? gender;
  final SynastryProfileOrientation? orientation;
  final ValueChanged<SynastryProfileGender> onGenderSelected;
  final ValueChanged<SynastryProfileOrientation> onOrientationSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SynastryProfileSheetField(
          label: l10n.onboardingGender,
          child: Wrap(
            spacing: 8.w,
            children: [
              for (final option in SynastryProfileGender.values)
                KeyedSubtree(
                  key: SynastryKey.intent(option.name),
                  child: AppChip(
                    label: switch (option) {
                      SynastryProfileGender.male => l10n.onboardingGenderMale,
                      SynastryProfileGender.female =>
                        l10n.onboardingGenderFemale,
                      SynastryProfileGender.other => l10n.onboardingGenderOther,
                    },
                    selected: option == gender,
                    onTap: () => onGenderSelected(option),
                  ),
                ),
            ],
          ),
        ),
        if (gender == SynastryProfileGender.other) ...[
          SizedBox(height: AppSpacing.sm),
          Text(
            l10n.onboardingSexualOrientation,
            style: typography.body.compact.copyWith(
              color: colors.text.onPrimary,
            ),
          ),
          8.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final option in SynastryProfileOrientation.values)
                AppChip(
                  label: option.name.capitalizeFirstLetter,
                  selected: orientation == option,
                  onTap: () => onOrientationSelected(option),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
