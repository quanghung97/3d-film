import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_field.dart';

/// Relationship goal for the reading sent when the partner is saved.
///
/// Lives in the sheet rather than on the tab because saving a partner also
/// sends their reading, and `POST /synastry` requires an intent.
class SynastryProfileIntentSection extends StatelessWidget {
  const SynastryProfileIntentSection({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final SynastryRelationshipIntent? value;
  final ValueChanged<SynastryRelationshipIntent> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SynastryProfileSheetField(
      label: l10n.synastryIntentLabel,
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          for (final option in SynastryRelationshipIntent.values)
            KeyedSubtree(
              key: SynastryKey.profileIntent(option.name),
              child: AppChip(
                label: switch (option) {
                  SynastryRelationshipIntent.love => l10n.synastryIntentLove,
                  SynastryRelationshipIntent.friendship =>
                    l10n.synastryIntentFriendship,
                  SynastryRelationshipIntent.partnership =>
                    l10n.synastryIntentPartnership,
                },
                selected: option == value,
                onTap: () => onChanged(option),
              ),
            ),
        ],
      ),
    );
  }
}
