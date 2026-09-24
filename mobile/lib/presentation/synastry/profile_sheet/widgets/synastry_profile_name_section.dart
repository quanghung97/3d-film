import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/profile_sheet/widgets/synastry_profile_sheet_field.dart';

/// Name input for the partner profile.
class SynastryProfileNameSection extends StatelessWidget {
  const SynastryProfileNameSection({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SynastryProfileSheetField(
      label: l10n.onboardingYourName,
      child: AppInput(
        initialValue: value,
        fieldKey: SynastryKey.profileName,
        placeholder: l10n.onboardingNamePlaceholder,
        onChanged: onChanged,
      ),
    );
  }
}
