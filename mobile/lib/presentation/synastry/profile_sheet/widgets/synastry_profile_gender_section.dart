import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_field.dart';

/// Gender choices for the partner profile.
class SynastryProfileGenderSection extends StatelessWidget {
  const SynastryProfileGenderSection({
    required this.gender,
    required this.onGenderSelected,
    super.key,
  });

  final SynastryProfileGender? gender;
  final ValueChanged<SynastryProfileGender> onGenderSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SynastryProfileSheetField(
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
                  SynastryProfileGender.female => l10n.onboardingGenderFemale,
                  SynastryProfileGender.other => l10n.onboardingGenderOther,
                },
                selected: option == gender,
                onTap: () => onGenderSelected(option),
              ),
            ),
        ],
      ),
    );
  }
}
