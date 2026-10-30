import 'package:flutter/material.dart';
import 'package:astara/common/widgets/input/app_input.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_field.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';

/// Birth-date input and its inline picker.
class SynastryProfileBirthDateSection extends StatelessWidget {
  const SynastryProfileBirthDateSection({
    required this.value,
    required this.onTap,
    super.key,
  });

  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SynastryProfileSheetField(
      label: l10n.synastryBirthDateLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppInput(
            type: AppInputType.calendar,
            fieldKey: SynastryKey.profileBirthDate,
            readOnly: true,
            initialValue: value?.toYYYYMMDD() ?? '',
            placeholder: l10n.synastryBirthDateHint,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
